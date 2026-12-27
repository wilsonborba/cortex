import 'dart:async';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/settings.dart';
import '../../../dal/local/legal_consent_store.dart';
import '../../../dal/remote/auth_api_adapter.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../preferences.dart';
import '../theme/app_icons.dart';
import '../theme/theme.dart';
import '../theme/tokens.dart';
import '../widgets/common/buttons.dart';
import '../widgets/common/states.dart';
import 'account_menu.dart';
import 'details_panel.dart';
import 'legal_acceptance_panel.dart';

class _Destination {
  const _Destination(this.path, this.icon, this.selectedIcon, this.label);
  final String path;
  final AsodyaIconData icon, selectedIcon;
  AsodyaIconData iconFor(bool selected) => selected ? selectedIcon : icon;
  final String Function(AppLocalizations) label;
}

final _chats = _Destination(
  '/v1/chats',
  AppIcons.chats,
  AppIcons.chatsSelected,
  (l) => l.chats,
);
final _remote = _Destination(
  '/v1/remote',
  AppIcons.systemTheme,
  AppIcons.systemTheme,
  (l) => l.remoteSessionsTitle,
);

/// Sharp `0px` active indicator bar (`AS3.RULE.02`, `N06`).
class _Indicator extends StatelessWidget {
  const _Indicator({required this.selected});
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    return Container(
      width: Strokes.navIndicator,
      height: Space.s24,
      color: selected ? p.brandForeground1 : Colors.transparent,
    );
  }
}

/// Workspace sidebar navigation item with sharp `0px` left active indicator.
class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.itemKey,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final Key itemKey;
  final AsodyaIconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final radius = selected
        ? AsodyaRadius.forAccentEdge(
            AsodyaAccentEdge.left,
            baseRadius: Radii.control,
          )
        : BorderRadius.circular(Radii.control);
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? p.selected : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          key: itemKey,
          borderRadius: radius,
          hoverColor: p.subtleHover,
          onTap: onTap,
          child: SizedBox(
            height: Space.s40,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    Space.s12,
                    Space.s8,
                    Space.s10,
                    Space.s8,
                  ),
                  child: Row(
                    children: [
                      AppIcon(
                        icon,
                        size: IconSizes.navigation,
                        color: selected ? p.brandForeground1 : p.text2,
                      ),
                      const SizedBox(width: Space.s8),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: selected
                              ? TextStyles.body1Strong.copyWith(color: p.text)
                              : TextStyles.body1.copyWith(color: p.text2),
                        ),
                      ),
                    ],
                  ),
                ),
                _Indicator(selected: selected),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Collapsed rail icon item with tooltip and sharp `0px` active indicator.
class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.selected = false,
    this.itemKey,
  });
  final String tooltip;
  final AsodyaIconData icon;
  final VoidCallback onPressed;
  final bool selected;
  final Key? itemKey;
  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final radius = selected
        ? AsodyaRadius.forAccentEdge(
            AsodyaAccentEdge.left,
            baseRadius: Radii.control,
          )
        : BorderRadius.circular(Radii.control);
    return SizedBox(
      width: Space.railWidth,
      height: Space.s40,
      child: Stack(
        alignment: Alignment.center,
        children: [
          IconButton(
            key: itemKey,
            tooltip: tooltip,
            isSelected: selected,
            style: IconButton.styleFrom(
              fixedSize: const Size.square(Space.s40),
              minimumSize: const Size.square(Space.s40),
              backgroundColor: selected ? p.selected : null,
              shape: RoundedRectangleBorder(borderRadius: radius),
            ),
            icon: AppIcon(
              icon,
              size: IconSizes.navigation,
              color: selected ? p.brandForeground1 : p.text2,
            ),
            onPressed: onPressed,
          ),
          Positioned(
            left: 0,
            child: _Indicator(selected: selected),
          ),
        ],
      ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.location,
    required this.child,
    required this.details,
    required this.onLogOut,
    this.chatList,
    this.emailLoader,
    this.accountLoader,
    this.legalEnabled = false,
    this.legalOnMissingSession,
    this.legalPanel,
    this.legalConsentStore,
  });

  final String location;
  final Widget child;
  final DetailsController details;
  final VoidCallback onLogOut;
  final Widget? chatList;
  final Future<String?> Function()? emailLoader;
  final Future<UserAccountInfo?> Function()? accountLoader;
  final bool legalEnabled;
  final Future<void> Function()? legalOnMissingSession;
  final Widget? legalPanel;
  final LegalConsentStore? legalConsentStore;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final fallback = Preferences();
  String? email;
  String? userUuidId;
  int emailGeneration = 0;

  @override
  void initState() {
    super.initState();
    final generation = emailGeneration;
    if (widget.accountLoader != null) {
      widget.accountLoader!()
          .then((account) {
            if (mounted && generation == emailGeneration && account != null) {
              setState(() {
                email = account.email;
                userUuidId = account.userUuidId;
              });
            }
          })
          .catchError((Object _) {});
    } else {
      widget.emailLoader
          ?.call()
          .then((value) {
            if (mounted && generation == emailGeneration) {
              setState(() => email = value);
            }
          })
          .catchError((Object _) {});
    }
  }

  @override
  void dispose() {
    fallback.dispose();
    super.dispose();
  }

  Future<void> _openExternal(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Widget _account(
    Preferences preferences, {
    bool iconOnly = false,
    VoidCallback? onSettings,
    VoidCallback? onUsage,
  }) => AccountMenu(
    desktopUpdates: true,
    preferences: preferences,
    onSettings: onSettings,
    onUsage: onUsage,
    email: email,
    userUuidId: userUuidId,
    iconOnly: iconOnly,
    onLogOut: () {
      setState(() {
        email = null;
        userUuidId = null;
      });
      widget.onLogOut();
    },
  );

  bool _at(String path) =>
      widget.location == path || widget.location.startsWith('$path/');

  Widget _sidebar(
    BuildContext context,
    Preferences prefs, {
    bool drawer = false,
  }) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    void go(String path) {
      if (drawer) Navigator.of(context).pop();
      context.go(path);
    }

    return Container(
      key: const Key('sidebar'),
      width: Space.sidebarWidth,
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(right: BorderSide(color: p.divider)),
      ),
      padding: const EdgeInsets.all(Space.s12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const AsodyaLogo(
                AsodyaAppId.cortex,
                size: Space.s28,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: Space.s8),
              Expanded(
                child: Text(
                  'Cortex',
                  style: TextStyles.subtitle2.copyWith(color: p.text),
                ),
              ),
              IconButton(
                key: const Key('sidebar-toggle'),
                tooltip: drawer ? l.close : l.collapseSidebar,
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(Space.s32),
                  minimumSize: const Size.square(Space.s32),
                ),
                icon: AppIcon(
                  drawer ? AppIcons.close : AppIcons.menu,
                  size: IconSizes.navigation,
                ),
                onPressed: () {
                  if (drawer) {
                    Navigator.of(context).pop();
                  } else {
                    prefs.collapsed = true;
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: Space.s16),
          AppButton.primary(
            label: l.newChat,
            icon: AppIcons.newChat,
            size: ButtonSize.medium,
            onPressed: () => go('/v1/chats'),
          ),
          const SizedBox(height: Space.s8),
          AppButton(
            label: l.temporaryChat,
            kind: ButtonKind.subtle,
            icon: AppIcons.temporaryChat,
            size: ButtonSize.medium,
            onPressed: () => go('/v1/chats/temporary'),
          ),
          const SizedBox(height: Space.s16),
          _NavItem(
            itemKey: Key('nav-${_remote.path}'),
            icon: _remote.iconFor(_at(_remote.path)),
            label: _remote.label(l),
            selected: _at(_remote.path),
            onTap: () => go(_remote.path),
          ),
          Expanded(
            child:
                widget.chatList ??
                EmptyState(
                  title: l.noChatsYet,
                  icon: AppIcons.chats,
                  size: AsodyaStateSize.compact,
                ),
          ),
          const Divider(),
          const SizedBox(height: Space.s4),
          _NavItem(
            itemKey: const Key('nav-support'),
            icon: AppIcons.support,
            label: l.support,
            selected: false,
            onTap: () {
              if (drawer) Navigator.of(context).pop();
              unawaited(_openExternal(AppSettings.cortexSupportUrl));
            },
          ),
          _NavItem(
            itemKey: const Key('nav-profile'),
            icon: AppIcons.profile,
            label: l.profile,
            selected: false,
            onTap: () {
              if (drawer) Navigator.of(context).pop();
              unawaited(_openExternal(AppSettings.asodyaProfileUrl));
            },
          ),
          const SizedBox(height: Space.s4),
          _account(
            prefs,
            onSettings: () {
              if (drawer) Navigator.of(context).pop();
              context.push('/v1/settings');
            },
            onUsage: () {
              if (drawer) Navigator.of(context).pop();
              context.go('/v1/settings/usage');
            },
          ),
        ],
      ),
    );
  }

  Widget _rail(BuildContext context, Preferences prefs, bool expandable) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    return Container(
      key: const Key('rail'),
      width: Space.railWidth,
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(right: BorderSide(color: p.divider)),
      ),
      padding: const EdgeInsets.symmetric(vertical: Space.s12),
      child: Column(
        children: [
          if (expandable) ...[
            _RailItem(
              itemKey: const Key('sidebar-toggle'),
              tooltip: l.expandSidebar,
              icon: AppIcons.menu,
              onPressed: () => prefs.collapsed = false,
            ),
            const SizedBox(height: Space.s8),
          ],
          _RailItem(
            tooltip: l.newChat,
            icon: AppIcons.newChat,
            onPressed: () => context.go('/v1/chats'),
          ),
          const SizedBox(height: Space.s2),
          _RailItem(
            tooltip: l.temporaryChat,
            icon: AppIcons.temporaryChat,
            onPressed: () => context.go('/v1/chats/temporary'),
          ),
          const SizedBox(height: Space.s8),
          for (final d in [_chats, _remote]) ...[
            _RailItem(
              tooltip: d.label(l),
              icon: d.iconFor(_at(d.path)),
              selected: _at(d.path),
              onPressed: () => context.go(d.path),
            ),
            const SizedBox(height: Space.s2),
          ],
          const Spacer(),
          _RailItem(
            itemKey: const Key('rail-support'),
            tooltip: l.support,
            icon: AppIcons.support,
            onPressed: () =>
                unawaited(_openExternal(AppSettings.cortexSupportUrl)),
          ),
          const SizedBox(height: Space.s2),
          _RailItem(
            itemKey: const Key('rail-profile'),
            tooltip: l.profile,
            icon: AppIcons.profile,
            onPressed: () =>
                unawaited(_openExternal(AppSettings.asodyaProfileUrl)),
          ),
          const SizedBox(height: Space.s4),
          _account(prefs, iconOnly: true),
        ],
      ),
    );
  }

  Widget _details(BuildContext context) => ValueListenableBuilder<Widget?>(
    valueListenable: widget.details,
    builder: (context, content, _) {
      if (content == null) return const SizedBox();
      final p = Palette.from(context);
      return Container(
        key: const Key('details-panel'),
        width: Space.detailsWidth,
        decoration: BoxDecoration(
          color: p.surface,
          border: Border(left: BorderSide(color: p.divider)),
        ),
        child: _DetailsBody(details: widget.details, content: content),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    final prefs = PreferencesScope.maybeOf(context) ?? fallback;
    return PreferencesScope(
      preferences: prefs,
      child: ListenableBuilder(
        listenable: prefs,
        builder: (context, _) {
          final size = SizeClass.of(MediaQuery.sizeOf(context).width);
          final compact = size == SizeClass.compact;
          final expanded = size == SizeClass.expanded;
          final l = AppLocalizations.of(context);
          final p = Palette.from(context);
          return CallbackShortcuts(
            bindings: {
              const SingleActivator(LogicalKeyboardKey.escape):
                  widget.details.close,
            },
            child: Scaffold(
              appBar: compact
                  ? AppBar(
                      toolbarHeight: AsodyaSpacing.mobileHeaderHeight,
                      backgroundColor: p.surface,
                      surfaceTintColor: Colors.transparent,
                      elevation: 0,
                      bottom: PreferredSize(
                        preferredSize: const Size.fromHeight(1),
                        child: Divider(height: 1, color: p.divider),
                      ),
                      title: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AsodyaLogo(
                            AsodyaAppId.cortex,
                            size: Space.s24,
                            excludeFromSemantics: true,
                          ),
                          SizedBox(width: Space.s8),
                          Text('Cortex'),
                        ],
                      ),
                      leading: Builder(
                        builder: (context) => IconButton(
                          key: const Key('drawer-button'),
                          tooltip: l.menu,
                          icon: const AppIcon(AppIcons.menu),
                          onPressed: () => Scaffold.of(context).openDrawer(),
                        ),
                      ),
                    )
                  : null,
              drawer: compact
                  ? Drawer(
                      width: AsodyaWorkspaceShell.mobileDrawerWidth,
                      child: ListTileTheme.merge(
                        minTileHeight: Controls.minTouch,
                        child: Builder(
                          builder: (context) => SafeArea(
                            child: _sidebar(context, prefs, drawer: true),
                          ),
                        ),
                      ),
                    )
                  : null,
              body: Row(
                children: [
                  if (!compact)
                    expanded && !prefs.collapsed
                        ? _sidebar(context, prefs)
                        : _rail(context, prefs, expanded),
                  Expanded(
                    key: const ValueKey('workspace'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (expanded)
                          Container(
                            key: const Key('workspace-desktop-chrome'),
                            height: 44,
                            padding: const EdgeInsets.symmetric(
                              horizontal: Space.s16,
                            ),
                            decoration: BoxDecoration(
                              color: p.surface,
                              border: Border(
                                bottom: BorderSide(color: p.divider),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                AsodyaLanguageSelector(
                                  activeLanguageCode: Localizations.localeOf(
                                    context,
                                  ).languageCode,
                                  options: AsodyaLanguageOption.defaults,
                                  tooltip: l.language,
                                  height: 34,
                                  onSelected: (code) {
                                    final normalized = code
                                        .trim()
                                        .toLowerCase();
                                    prefs.locale = normalized == 'pt'
                                        ? const Locale('pt', 'BR')
                                        : Locale(normalized);
                                  },
                                ),
                                const SizedBox(width: Space.s8),
                                AsodyaThemeToggle(
                                  size: 34,
                                  tooltip: l.themeSwitch,
                                  onPressed: () {
                                    final isDark =
                                        Theme.of(context).brightness ==
                                        Brightness.dark;
                                    prefs.theme = isDark
                                        ? ThemeMode.light
                                        : ThemeMode.dark;
                                  },
                                ),
                              ],
                            ),
                          ),
                        widget.legalPanel ??
                            LegalAcceptancePanel(
                              location: widget.location,
                              enabled: widget.legalEnabled,
                              onMissingSession: widget.legalOnMissingSession,
                              consentStore: widget.legalConsentStore,
                            ),
                        Expanded(
                          child: expanded
                              ? widget.child
                              : _DetailsSheet(
                                  details: widget.details,
                                  child: SafeArea(child: widget.child),
                                ),
                        ),
                      ],
                    ),
                  ),
                  if (expanded) _details(context),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody({
    required this.details,
    required this.content,
    this.onClose,
    this.sheet = false,
  });
  final DetailsController details;
  final Widget content;
  final VoidCallback? onClose;
  final bool sheet;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final body = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(Space.s16, 0, Space.s16, Space.s16),
      child: content,
    );
    return Column(
      mainAxisSize: sheet ? MainAxisSize.min : MainAxisSize.max,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.s16,
            Space.s12,
            Space.s8,
            Space.s8,
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    l.details,
                    style: TextStyles.subtitle2.copyWith(color: p.text),
                  ),
                ),
              ),
              IconButton(
                tooltip: l.close,
                style: IconButton.styleFrom(
                  fixedSize: const Size.square(Space.s32),
                  minimumSize: const Size.square(Space.s32),
                ),
                icon: const AppIcon(AppIcons.close, size: IconSizes.action),
                onPressed: onClose ?? details.close,
              ),
            ],
          ),
        ),
        if (sheet) Flexible(child: body) else Expanded(child: body),
      ],
    );
  }
}

class _DetailsSheet extends StatefulWidget {
  const _DetailsSheet({required this.details, required this.child});
  final DetailsController details;
  final Widget child;
  @override
  State<_DetailsSheet> createState() => _DetailsSheetState();
}

class _DetailsSheetState extends State<_DetailsSheet> {
  @override
  void initState() {
    super.initState();
    widget.details.addListener(_open);
  }

  @override
  void dispose() {
    widget.details.removeListener(_open);
    super.dispose();
  }

  Widget _keys(BuildContext context, Widget child) => CallbackShortcuts(
    bindings: {
      const SingleActivator(LogicalKeyboardKey.escape): () =>
          Navigator.pop(context),
    },
    child: Focus(autofocus: true, child: child),
  );

  Future<void> _open() async {
    final content = widget.details.value;
    if (content == null || !mounted) return;
    final p = Palette.from(context);
    final b = Theme.of(context).brightness;
    final compact =
        SizeClass.of(MediaQuery.sizeOf(context).width) == SizeClass.compact;
    final duration = MediaQuery.maybeDisableAnimationsOf(context) == true
        ? Duration.zero
        : MotionDurations.slow;
    if (compact) {
      await showModalBottomSheet<void>(
        context: context,
        barrierColor: p.overlay,
        backgroundColor: Colors.transparent,
        elevation: 0,
        isScrollControlled: true,
        sheetAnimationStyle: AnimationStyle(
          curve: MotionCurves.decelerateMid,
          duration: duration,
        ),
        builder: (sheetContext) => _keys(
          sheetContext,
          Container(
            key: const Key('details-sheet'),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.9,
            ),
            decoration: BoxDecoration(
              color: p.raised,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(Radii.sheet),
              ),
              border: Border.all(color: p.stroke),
              boxShadow: Shadows.shadow64(b),
            ),
            child: SafeArea(
              top: false,
              child: _DetailsBody(
                details: widget.details,
                content: content,
                sheet: true,
                onClose: () => Navigator.pop(sheetContext),
              ),
            ),
          ),
        ),
      );
    } else {
      await showGeneralDialog<void>(
        context: context,
        barrierDismissible: true,
        barrierLabel: AppLocalizations.of(context).close,
        barrierColor: p.overlay,
        transitionDuration: duration,
        pageBuilder: (dialogContext, _, _) => Align(
          alignment: Alignment.centerRight,
          child: _keys(
            dialogContext,
            Material(
              key: const Key('details-sheet'),
              color: p.raised,
              child: Container(
                width: Space.detailsWidth,
                height: double.infinity,
                decoration: BoxDecoration(
                  border: Border(left: BorderSide(color: p.divider)),
                  boxShadow: Shadows.shadow64(b),
                ),
                child: SafeArea(
                  child: _DetailsBody(
                    details: widget.details,
                    content: content,
                    onClose: () => Navigator.pop(dialogContext),
                  ),
                ),
              ),
            ),
          ),
        ),
        transitionBuilder: (_, animation, _, child) => SlideTransition(
          position: Tween(begin: const Offset(1, 0), end: Offset.zero).animate(
            CurvedAnimation(
              parent: animation,
              curve: MotionCurves.decelerateMid,
              reverseCurve: MotionCurves.accelerateMid,
            ),
          ),
          child: child,
        ),
      );
    }
    widget.details.close();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
