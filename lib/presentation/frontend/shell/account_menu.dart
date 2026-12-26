import 'dart:async';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/settings.dart';
import '../../../dal/local/desktop_installation.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../preferences.dart';
import '../theme/app_icons.dart';
import '../theme/tokens.dart';
import '../widgets/common/desktop_update_dialog.dart';
import '../widgets/common/segmented_switch.dart';
import '../widgets/common/surfaces.dart';

/// The three supported languages of the segmented switch.
const _languages = [
  ('en', Locale('en'), 'EN'),
  ('pt', Locale('pt', 'BR'), 'PT'),
  ('th', Locale('th'), 'TH'),
];

/// Language switch "EN | PT | TH".
class LanguageSwitch extends StatelessWidget {
  const LanguageSwitch({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final code = Localizations.localeOf(context).languageCode;
    final names = {
      'en': l.languageEnglish,
      'pt': l.languagePortugueseBrazil,
      'th': l.languageThai,
    };
    return SegmentedSwitch<String>(
      key: const Key('language-switch'),
      label: l.language,
      selected: _languages.any((e) => e.$1 == code) ? code : 'en',
      onChanged: (v) =>
          preferences.locale = _languages.firstWhere((e) => e.$1 == v).$2,
      options: [
        for (final (code, _, text) in _languages)
          SegmentOption(value: code, text: text, tooltip: names[code]!),
      ],
    );
  }
}

/// Theme switch with 3 Spectrum 2 icon options: System, Light, Dark.
class ThemeSwitch extends StatelessWidget {
  const ThemeSwitch({super.key, required this.preferences});
  final Preferences preferences;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SegmentedSwitch<ThemeMode>(
      key: const Key('theme-switch'),
      label: l.themeSwitch,
      selected: preferences.theme,
      onChanged: (v) => preferences.theme = v,
      options: [
        SegmentOption(
          value: ThemeMode.system,
          icon: AppIcons.systemTheme,
          tooltip: l.systemChoice,
        ),
        SegmentOption(
          value: ThemeMode.light,
          icon: AppIcons.lightTheme,
          tooltip: l.lightChoice,
        ),
        SegmentOption(
          value: ThemeMode.dark,
          icon: AppIcons.darkTheme,
          tooltip: l.darkChoice,
        ),
      ],
    );
  }
}

/// Shared 32 px circular user avatar.
///
/// Loads `GET /user/avatar/v1/{user_uuid_id}` when [userUuidId] is available
/// (ASB.FINAL) and falls back cleanly to the email initial or Spectrum 2 user
/// icon when offline or when no custom avatar is uploaded.
class AccountAvatar extends StatelessWidget {
  const AccountAvatar({
    super.key,
    this.email,
    this.userUuidId,
    this.size = Space.s32,
  });

  final String? email;
  final String? userUuidId;
  final double size;

  Widget _fallback(Palette p) {
    final letter = (email ?? '').trim();
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: p.brandBackground2,
        shape: BoxShape.circle,
        border: Border.all(color: p.stroke),
      ),
      child: letter.isEmpty
          ? AppIcon(AppIcons.account, size: IconSizes.small, color: p.text2)
          : Text(
              letter.characters.first.toUpperCase(),
              style: TextStyles.caption1Strong.copyWith(color: p.text),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    final uuid = (userUuidId ?? '').trim();
    if (uuid.isEmpty) return _fallback(p);
    return ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: Image.network(
          AppSettings.userAvatarUrl(uuid),
          key: const Key('shared-user-avatar-image'),
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _fallback(p),
          loadingBuilder: (context, child, progress) =>
              progress == null ? child : _fallback(p),
        ),
      ),
    );
  }
}

/// Account menu at the bottom of the workspace sidebar and collapsed rail.
class AccountMenu extends StatefulWidget {
  const AccountMenu({
    super.key,
    required this.preferences,
    required this.onLogOut,
    this.email,
    this.userUuidId,
    this.iconOnly = false,
    this.onSettings,
    this.onUsage,
    this.desktopUpdates = false,
  });

  final Preferences preferences;
  final VoidCallback onLogOut;
  final String? email;
  final String? userUuidId;
  final bool iconOnly;
  final VoidCallback? onSettings;
  final VoidCallback? onUsage;
  final bool desktopUpdates;

  @override
  State<AccountMenu> createState() => _AccountMenuState();
}

class _AccountMenuState extends State<AccountMenu> {
  final focus = FocusNode();
  final first = FocusNode(debugLabel: 'account-settings');

  @override
  void dispose() {
    focus.dispose();
    first.dispose();
    super.dispose();
  }

  void _focusFirst() {
    if (FocusManager.instance.highlightMode != FocusHighlightMode.traditional) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && first.context != null) first.requestFocus();
    });
  }

  Future<void> _openUrl(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Widget _switchRow(String label, Widget control) => Actions(
    actions: {
      DirectionalFocusIntent: CallbackAction<DirectionalFocusIntent>(
        onInvoke: (intent) {
          final node = FocusManager.instance.primaryFocus;
          switch (intent.direction) {
            case TraversalDirection.down || TraversalDirection.right:
              node?.nextFocus();
            case TraversalDirection.up || TraversalDirection.left:
              node?.previousFocus();
          }
          return null;
        },
      ),
    },
    child: Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.s8,
        vertical: Space.s6,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyles.body1.copyWith(
                color: Palette.from(context).text,
              ),
            ),
          ),
          const SizedBox(width: Space.s12),
          control,
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final prefs = widget.preferences;
    final style = Theme.of(context).menuTheme.style ?? const MenuStyle();
    return ListenableBuilder(
      listenable: prefs,
      builder: (context, _) => MenuAnchor(
        clipBehavior: Clip.none,
        childFocusNode: focus,
        onOpen: _focusFirst,
        style: style.copyWith(
          alignment: Alignment.topLeft,
          minimumSize: const WidgetStatePropertyAll(Size(220, 0)),
        ),
        menuChildren: [
          if (widget.iconOnly) ...[
            Padding(
              padding: const EdgeInsets.all(Space.s8),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: Space.sidebarWidth),
                child: Text(
                  widget.email ?? l.account,
                  key: const Key('account-email'),
                  style: TextStyles.caption1.copyWith(color: p.muted),
                  softWrap: true,
                ),
              ),
            ),
            const MenuGroupDivider(),
          ],
          MenuItemButton(
            focusNode: first,
            leadingIcon: const AppIcon(AppIcons.settings),
            onPressed: widget.onSettings ?? () => context.push('/v1/settings'),
            child: Text(l.settings),
          ),
          MenuItemButton(
            key: const Key('account-usage'),
            leadingIcon: const AppIcon(AppIcons.usage),
            onPressed:
                widget.onUsage ?? () => context.push('/v1/settings/usage'),
            child: Text(l.usage),
          ),
          MenuItemButton(
            key: const Key('menu-profile'),
            leadingIcon: const AppIcon(AppIcons.profile),
            onPressed: () => unawaited(_openUrl(AppSettings.asodyaProfileUrl)),
            child: Text(l.profile),
          ),
          MenuItemButton(
            key: const Key('menu-support'),
            leadingIcon: const AppIcon(AppIcons.support),
            onPressed: () => unawaited(_openUrl(AppSettings.cortexSupportUrl)),
            child: Text(l.support),
          ),
          const MenuGroupDivider(),
          MenuItemButton(
            key: const Key('menu-terms-of-service'),
            leadingIcon: const AppIcon(AppIcons.document),
            onPressed: () => unawaited(_openUrl(AppSettings.asodyaTermsUrl)),
            child: Text(l.legalTerms),
          ),
          MenuItemButton(
            key: const Key('menu-privacy-policy'),
            leadingIcon: const AppIcon(AppIcons.securityBlock),
            onPressed: () => unawaited(_openUrl(AppSettings.asodyaPrivacyUrl)),
            child: Text(l.legalPrivacy),
          ),
          MenuItemButton(
            key: const Key('menu-consent'),
            leadingIcon: const AppIcon(AppIcons.consent),
            onPressed: () => unawaited(_openUrl(AppSettings.asodyaConsentUrl)),
            child: Text(l.legalConsent),
          ),
          _switchRow(l.themeSwitch, ThemeSwitch(preferences: prefs)),
          _switchRow(l.language, LanguageSwitch(preferences: prefs)),
          const MenuGroupDivider(),
          if (widget.desktopUpdates && desktopPlatform != null)
            MenuItemButton(
              key: const Key('desktop-check-updates'),
              leadingIcon: const AppIcon(AppIcons.retry),
              onPressed: () =>
                  showDesktopUpdateDialog(context, desktopPlatform!),
              child: Text(l.desktopUpdateCheck),
            ),
          MenuItemButton(
            leadingIcon: const AppIcon(AppIcons.logOut),
            onPressed: widget.onLogOut,
            child: Text(l.logOut),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.s12,
              Space.s4,
              Space.s12,
              Space.s8,
            ),
            child: SizedBox(
              width: Space.sidebarWidth - Space.s24,
              height: MediaQuery.textScalerOf(context).scale(20),
              child: AsodyaVersionLabel(
                key: const Key('account-version'),
                version: AppSettings.appVersion,
                deployedAt: AppSettings.deployedAt,
              ),
            ),
          ),
        ],
        builder: (context, controller, _) {
          void toggle() =>
              controller.isOpen ? controller.close() : controller.open();
          if (widget.iconOnly) {
            return IconButton(
              key: const Key('account-button'),
              focusNode: focus,
              tooltip: l.account,
              onPressed: toggle,
              icon: AccountAvatar(
                email: widget.email,
                userUuidId: widget.userUuidId,
              ),
            );
          }
          return TextButton(
            key: const Key('account-button'),
            focusNode: focus,
            onPressed: toggle,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.all(Space.s8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Radii.control),
              ),
            ),
            child: Row(
              children: [
                AccountAvatar(
                  email: widget.email,
                  userUuidId: widget.userUuidId,
                ),
                const SizedBox(width: Space.s8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l.account,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyles.body1.copyWith(color: p.text),
                      ),
                      if (widget.email != null)
                        Text(
                          widget.email!,
                          key: const Key('account-email'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyles.caption1.copyWith(color: p.muted),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
