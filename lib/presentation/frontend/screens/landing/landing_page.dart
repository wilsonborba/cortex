import 'dart:async';
import 'dart:math' as math;

import 'package:asodya_ui/asodya_ui.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/settings.dart';
import '../../../../dal/remote/android_download_api.dart';
import '../../../../dal/remote/auth_api_adapter.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../preferences.dart';
import '../../shell/account_menu.dart';
import '../../theme/app_icons.dart';
import '../../theme/theme.dart';
import '../../theme/tokens.dart';
import '../../widgets/common/buttons.dart';
import '../../widgets/common/states.dart';
import '../../widgets/common/surfaces.dart';
import 'apple_install_section.dart';
import 'cli_install_section.dart';
import 'code_snippet.dart';
import 'demo.dart';
import 'diagrams.dart';
import 'engineering_page.dart';
import 'inspection_demo.dart';

const hippocampusRepo = 'https://github.com/wilsonborba/hippocampus';
const asodyaSite = AppSettings.asodyaBaseUrl;

/// Research basis for retrieval, context, and reasoning design.
const research = [
  (
    'Lost in the Middle',
    'Liu et al., TACL 2024',
    'https://arxiv.org/abs/2307.03172',
  ),
  ('RECOMP', 'Xu, Shi, Choi, ICLR 2024', 'https://arxiv.org/abs/2310.04408'),
  (
    'Corrective RAG (CRAG)',
    'Yan et al., 2024',
    'https://arxiv.org/abs/2401.15884',
  ),
  (
    'Reciprocal Rank Fusion',
    'Cormack, Clarke, Buttcher, SIGIR 2009',
    'https://doi.org/10.1145/1571941.1572114',
  ),
  (
    'Distracted by irrelevant context',
    'Shi et al., ICML 2023',
    'https://arxiv.org/abs/2302.00093',
  ),
  (
    'Benchmarking LLMs in RAG',
    'Chen et al., AAAI 2024',
    'https://arxiv.org/abs/2309.01431',
  ),
  (
    'Same Task, More Tokens',
    'Levy, Jacoby, Goldberg, ACL 2024',
    'https://aclanthology.org/2024.acl-long.818/',
  ),
  (
    'Sensitivity to prompt formatting',
    'Sclar et al., ICLR 2024',
    'https://arxiv.org/abs/2310.11324',
  ),
  (
    'Let Me Speak Freely?',
    'Tam et al., 2024',
    'https://arxiv.org/abs/2408.02442',
  ),
  (
    'LLMs cannot self-correct reasoning yet',
    'Huang et al., ICLR 2024',
    'https://arxiv.org/abs/2310.01798',
  ),
  (
    'Chain-of-Verification',
    'Dhuliawala et al., 2023',
    'https://arxiv.org/abs/2309.11495',
  ),
];

enum LandingSection {
  product,
  overview,
  downloads,
  howItWorks,
  memory,
  engineering,
  faq,
}

extension _LandingSectionX on LandingSection {
  String get path => switch (this) {
    LandingSection.product => '/v1/home',
    LandingSection.overview => '/v1/home/overview',
    LandingSection.downloads => '/v1/home/downloads',
    LandingSection.howItWorks => '/v1/home/how-it-works',
    LandingSection.memory => '/v1/home/memory',
    LandingSection.engineering => '/v1/home/engineering',
    LandingSection.faq => '/v1/home/faq',
  };

  static LandingSection? fromSlug(String? slug) => switch (slug) {
    'overview' => LandingSection.overview,
    'downloads' => LandingSection.downloads,
    'how-it-works' => LandingSection.howItWorks,
    'memory' => LandingSection.memory,
    'engineering' => LandingSection.engineering,
    'faq' => LandingSection.faq,
    _ => null,
  };

  bool get isOverviewFamily => switch (this) {
    LandingSection.overview ||
    LandingSection.howItWorks ||
    LandingSection.memory ||
    LandingSection.engineering ||
    LandingSection.faq => true,
    _ => false,
  };

  String label(AppLocalizations l) => switch (this) {
    LandingSection.product => l.product,
    LandingSection.overview => l.overview,
    LandingSection.downloads => l.downloads,
    LandingSection.howItWorks => l.howItWorks,
    LandingSection.memory => l.memory,
    LandingSection.engineering => l.engineering,
    LandingSection.faq => l.faq,
  };
}

/// Public Cortex pages using Asodya v3 visual tokens, canonical top bar,
/// Cyber 3D floating cast visuals, and canonical footer.
class LandingPage extends StatelessWidget {
  const LandingPage({
    super.key,
    required this.onSignIn,
    this.section,
    this.signedIn = false,
    this.onOpenApp,
    this.onLogOut,
    this.emailLoader,
    this.accountLoader,
    this.androidDownloadLoader,
  });

  final VoidCallback onSignIn;
  final String? section;
  final bool signedIn;
  final VoidCallback? onOpenApp;
  final VoidCallback? onLogOut;
  final Future<String?> Function()? emailLoader;
  final Future<UserAccountInfo?> Function()? accountLoader;
  final Future<AndroidDownloadAvailability> Function()? androidDownloadLoader;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final size = SizeClass.of(MediaQuery.sizeOf(context).width);
    final current =
        _LandingSectionX.fromSlug(section) ?? LandingSection.product;
    void go(LandingSection subject) => context.go(subject.path);
    final start = signedIn ? (onOpenApp ?? onSignIn) : onSignIn;

    Widget sectionBlock(LandingSection? key, String title, Widget body) =>
        Padding(
          key: key == null ? null : ValueKey(key),
          padding: const EdgeInsets.only(top: Space.s40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(title, style: TextStyles.title3),
              ),
              const SizedBox(height: Space.s24),
              body,
            ],
          ),
        );

    Widget installOptions() => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const CliInstallSection(),
        const SizedBox(height: Space.s32),
        AndroidInstallSection(availabilityLoader: androidDownloadLoader),
        const SizedBox(height: Space.s32),
        const AppleInstallSection(),
      ],
    );

    final desktop = size == SizeClass.expanded;
    return Scaffold(
      endDrawer: desktop
          ? null
          : _LandingEndDrawer(
              current: current,
              signedIn: signedIn,
              onSignIn: onSignIn,
              onLogOut: onLogOut ?? () {},
              emailLoader: emailLoader,
              accountLoader: accountLoader,
              onSection: go,
            ),
      body: Column(
        children: [
          LandingHeader(
            size: size,
            current: current,
            onSignIn: onSignIn,
            onSection: go,
            account: signedIn
                ? LandingAccountMenu(
                    onLogOut: onLogOut ?? () {},
                    emailLoader: emailLoader,
                    accountLoader: accountLoader,
                  )
                : null,
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: Space.contentMaxWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.s24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (current.isOverviewFamily)
                          _OverviewSubTabs(current: current, onSelect: go),
                        if (current == LandingSection.product) ...[
                          _Hero(size: size, onSignIn: start),
                          sectionBlock(null, l.whatTitle, _What(size: size)),
                          Padding(
                            padding: const EdgeInsets.only(top: Space.section),
                            child: installOptions(),
                          ),
                        ],
                        if (current == LandingSection.overview) ...[
                          sectionBlock(
                            LandingSection.overview,
                            l.whatTitle,
                            _What(size: size),
                          ),
                          sectionBlock(
                            null,
                            l.pipelineTitle,
                            const PipelineDiagram(),
                          ),
                        ],
                        if (current == LandingSection.downloads)
                          sectionBlock(
                            LandingSection.downloads,
                            l.downloads,
                            installOptions(),
                          ),
                        if (current == LandingSection.howItWorks) ...[
                          sectionBlock(
                            LandingSection.howItWorks,
                            l.pipelineTitle,
                            const PipelineDiagram(),
                          ),
                          sectionBlock(null, l.webTitle, const _Web()),
                          sectionBlock(
                            null,
                            l.liveTitle,
                            _Bullets([
                              l.liveSteps,
                              l.liveReconnect,
                              l.liveStop,
                              l.liveStopThinking,
                            ]),
                          ),
                        ],
                        if (current == LandingSection.memory)
                          sectionBlock(
                            LandingSection.memory,
                            l.memoryTitle,
                            _Memory(size: size),
                          ),
                        if (current == LandingSection.engineering) ...[
                          sectionBlock(
                            LandingSection.engineering,
                            l.engTitle,
                            const EngineeringContent(),
                          ),
                          sectionBlock(
                            null,
                            l.researchTitle,
                            const _Research(),
                          ),
                          sectionBlock(
                            null,
                            l.securityTitle,
                            _Bullets([
                              l.securityShield,
                              l.securityIsolation,
                              l.securityLogs,
                            ]),
                          ),
                        ],
                        if (current == LandingSection.faq)
                          sectionBlock(
                            LandingSection.faq,
                            l.faq,
                            const _Faq(),
                          ),
                        if (current == LandingSection.product)
                          Padding(
                            padding: const EdgeInsets.only(top: Space.section),
                            child: _FinalAction(size: size, onSignIn: start),
                          ),
                        const _Footer(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Left-anchored sub-tabs inside `/overview` and dedicated Overview sub-pages (`AS3.NAV.VOCAB`, `N06`).
class _OverviewSubTabs extends StatelessWidget {
  const _OverviewSubTabs({required this.current, required this.onSelect});
  final LandingSection current;
  final ValueChanged<LandingSection> onSelect;

  static const _tabs = [
    LandingSection.overview,
    LandingSection.howItWorks,
    LandingSection.memory,
    LandingSection.engineering,
    LandingSection.faq,
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    return Container(
      key: const Key('overview-subtabs'),
      margin: const EdgeInsets.only(top: Space.s20),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.divider)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final tab in _tabs)
              _SubTabButton(
                tabKey: Key('subtab-${tab.name}'),
                label: tab == LandingSection.overview
                    ? l.featuresTab
                    : tab.label(l),
                selected: tab == current,
                onTap: () => onSelect(tab),
              ),
          ],
        ),
      ),
    );
  }
}

class _SubTabButton extends StatelessWidget {
  const _SubTabButton({
    required this.tabKey,
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final Key tabKey;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        key: tabKey,
        onTap: onTap,
        hoverColor: p.subtleHover,
        child: SizedBox(
          height: Space.s40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.s12),
            child: IntrinsicWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: selected
                            ? TextStyles.body1Strong.copyWith(color: p.text)
                            : TextStyles.body1.copyWith(color: p.text2),
                      ),
                    ),
                  ),
                  Container(
                    height: Strokes.thicker,
                    color: selected ? p.brandForeground1 : Colors.transparent,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Canonical Asodya v3 public top bar (`AS3.NAV.VOCAB`, `R02`, `B06`).
///
/// Left lockup: locked Cortex logo + clean `Cortex` title (clickable -> `/`).
/// Left-anchored primary tabs: `Overview`, `Downloads`, `About`, `Contact`.
/// Right controls: primary `Log in` CTA or shared user `Avatar` + compact menu.
class LandingHeader extends StatelessWidget {
  const LandingHeader({
    super.key,
    required this.size,
    required this.onSignIn,
    required this.onSection,
    this.current = LandingSection.product,
    this.account,
  });

  final SizeClass size;
  final LandingSection current;
  final VoidCallback onSignIn;
  final ValueChanged<LandingSection> onSection;
  final Widget? account;

  Future<void> _openExternal(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final prefs = PreferencesScope.maybeOf(context);
    final desktop = size == SizeClass.expanded;

    Widget navTab({
      required Key key,
      required String label,
      required bool active,
      required VoidCallback onPressed,
    }) {
      return Semantics(
        selected: active,
        button: true,
        child: TextButton(
          key: key,
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: active ? p.text : p.text2,
            backgroundColor: active ? p.selected : Colors.transparent,
            padding: const EdgeInsets.symmetric(
              horizontal: Space.s12,
              vertical: Space.s8,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: active
                  ? AsodyaRadius.forAccentEdge(
                      AsodyaAccentEdge.bottom,
                      baseRadius: Radii.control,
                    )
                  : BorderRadius.circular(Radii.control),
            ),
          ),
          child: Text(
            label,
            style: active
                ? TextStyles.body1Strong.copyWith(color: p.text)
                : TextStyles.body1.copyWith(color: p.text2),
          ),
        ),
      );
    }

    final brandLockup = InkWell(
      key: const Key('brand-home-link'),
      onTap: () => onSection(LandingSection.product),
      borderRadius: BorderRadius.circular(Radii.control),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.s4,
          vertical: Space.s4,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              label: l.logoDescription,
              image: true,
              child: const AsodyaLogo(
                AsodyaAppId.cortex,
                size: Space.s28,
                excludeFromSemantics: true,
              ),
            ),
            const SizedBox(width: Space.s8),
            Flexible(
              child: Text(
                'Cortex',
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: TextStyles.subtitle1.copyWith(color: p.text),
              ),
            ),
          ],
        ),
      ),
    );

    final String currentLang = Localizations.localeOf(context).languageCode;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    void setLang(String code) {
      if (prefs == null) return;
      final normalized = code.trim().toLowerCase();
      prefs.locale = normalized == 'pt'
          ? const Locale('pt', 'BR')
          : Locale(normalized);
    }

    void toggleTheme() {
      if (prefs == null) return;
      prefs.theme = isDark ? ThemeMode.light : ThemeMode.dark;
    }

    final double barHeight = desktop
        ? AsodyaSpacing.publicDesktopTopBarHeight
        : AsodyaSpacing.mobileHeaderHeight;

    return Container(
      key: const Key('landing-header'),
      height: barHeight,
      padding: EdgeInsets.symmetric(
        horizontal: size == SizeClass.compact ? Space.s12 : Space.s24,
      ),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(bottom: BorderSide(color: p.divider)),
      ),
      child: Row(
        children: [
          if (desktop) ...[
            brandLockup,
            const SizedBox(width: Space.s24),
            Expanded(
              child: SingleChildScrollView(
                key: const Key('header-links'),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    navTab(
                      key: const Key('link-overview'),
                      label: l.overview,
                      active: current.isOverviewFamily,
                      onPressed: () => onSection(LandingSection.overview),
                    ),
                    const SizedBox(width: Space.s4),
                    navTab(
                      key: const Key('link-downloads'),
                      label: l.downloads,
                      active: current == LandingSection.downloads,
                      onPressed: () => onSection(LandingSection.downloads),
                    ),
                    const SizedBox(width: Space.s4),
                    navTab(
                      key: const Key('link-about'),
                      label: l.about,
                      active: false,
                      onPressed: () =>
                          unawaited(_openExternal(AppSettings.asodyaAboutUrl)),
                    ),
                    const SizedBox(width: Space.s4),
                    navTab(
                      key: const Key('link-contact'),
                      label: l.contact,
                      active: false,
                      onPressed: () => unawaited(
                        _openExternal(AppSettings.asodyaSupportUrl),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: Space.s12),
            if (prefs != null) ...[
              ListenableBuilder(
                listenable: prefs,
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AsodyaLanguageSelector(
                      activeLanguageCode: currentLang,
                      options: AsodyaLanguageOption.defaults,
                      tooltip: l.language,
                      height: 36,
                      onSelected: setLang,
                    ),
                    const SizedBox(width: Space.s8),
                    AsodyaThemeToggle(
                      size: 36,
                      tooltip: l.themeSwitch,
                      onPressed: toggleTheme,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.s8),
            ],
            if (account != null)
              account!
            else
              AppButton.primary(
                label: l.logIn,
                size: ButtonSize.medium,
                onPressed: onSignIn,
              ),
          ] else ...[
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: brandLockup,
              ),
            ),
            const SizedBox(width: Space.s8),
            SizedBox(
              width: 44,
              height: 44,
              child: Builder(
                builder: (context) => IconButton(
                  key: const Key('section-menu'),
                  tooltip: l.menu,
                  icon: const AppIcon(AppIcons.menu),
                  onPressed: () => Scaffold.of(context).openEndDrawer(),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Account menu in the public header when a session is active.
class LandingAccountMenu extends StatefulWidget {
  const LandingAccountMenu({
    super.key,
    required this.onLogOut,
    this.emailLoader,
    this.accountLoader,
  });
  final VoidCallback onLogOut;
  final Future<String?> Function()? emailLoader;
  final Future<UserAccountInfo?> Function()? accountLoader;
  @override
  State<LandingAccountMenu> createState() => _LandingAccountMenuState();
}

class _LandingAccountMenuState extends State<LandingAccountMenu> {
  String? email;
  String? userUuidId;

  @override
  void initState() {
    super.initState();
    if (widget.accountLoader != null) {
      widget.accountLoader!().then((account) {
        if (mounted && account != null) {
          setState(() {
            email = account.email;
            userUuidId = account.userUuidId;
          });
        }
      });
    } else {
      widget.emailLoader?.call().then((value) {
        if (mounted && value != null) setState(() => email = value);
      });
    }
  }

  Future<void> _openExternal(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final prefs = PreferencesScope.maybeOf(context);
    return MenuAnchor(
      clipBehavior: Clip.none,
      style: (Theme.of(context).menuTheme.style ?? const MenuStyle()).copyWith(
        minimumSize: const WidgetStatePropertyAll(Size(220, 0)),
      ),
      menuChildren: [
        Padding(
          padding: const EdgeInsets.all(Space.s8),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: Space.menuMaxWidth),
            child: Text(
              email ?? l.account,
              key: const Key('landing-account-email'),
              style: TextStyles.caption1.copyWith(color: p.muted),
              softWrap: true,
            ),
          ),
        ),
        const MenuGroupDivider(),
        MenuItemButton(
          key: const Key('landing-profile'),
          leadingIcon: const AppIcon(AppIcons.profile),
          onPressed: () =>
              unawaited(_openExternal(AppSettings.asodyaProfileUrl)),
          child: Text(l.profile),
        ),
        MenuItemButton(
          key: const Key('landing-support'),
          leadingIcon: const AppIcon(AppIcons.support),
          onPressed: () =>
              unawaited(_openExternal(AppSettings.cortexSupportUrl)),
          child: Text(l.support),
        ),
        if (prefs != null) ...[
          const MenuGroupDivider(),
          ListenableBuilder(
            listenable: prefs,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.s8,
                vertical: Space.s4,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.language,
                          style: TextStyles.caption1.copyWith(color: p.muted),
                        ),
                      ),
                      const SizedBox(width: Space.s12),
                      LanguageSwitch(preferences: prefs),
                    ],
                  ),
                  const SizedBox(height: Space.s6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.themeSwitch,
                          style: TextStyles.caption1.copyWith(color: p.muted),
                        ),
                      ),
                      const SizedBox(width: Space.s12),
                      ThemeSwitch(preferences: prefs),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
        const MenuGroupDivider(),
        MenuItemButton(
          key: const Key('landing-log-out'),
          leadingIcon: const AppIcon(AppIcons.logOut),
          onPressed: widget.onLogOut,
          child: Text(l.logOut),
        ),
      ],
      builder: (context, controller, _) => IconButton(
        key: const Key('landing-account'),
        tooltip: l.account,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        icon: AccountAvatar(email: email, userUuidId: userUuidId),
      ),
    );
  }
}

/// Slide right navigation drawer for mobile and tablet public viewports
/// (`AS3.CHROME.MATRIX.01`: `288px` mobile / `300px` tablet, `X` close,
/// navigation links, Account/Sign In, PREFERENCES, and Rule 29 version footer).
class _LandingEndDrawer extends StatefulWidget {
  const _LandingEndDrawer({
    required this.current,
    required this.signedIn,
    required this.onSignIn,
    required this.onLogOut,
    required this.onSection,
    this.emailLoader,
    this.accountLoader,
  });

  final LandingSection current;
  final bool signedIn;
  final VoidCallback onSignIn;
  final VoidCallback onLogOut;
  final ValueChanged<LandingSection> onSection;
  final Future<String?> Function()? emailLoader;
  final Future<UserAccountInfo?> Function()? accountLoader;

  @override
  State<_LandingEndDrawer> createState() => _LandingEndDrawerState();
}

class _LandingEndDrawerState extends State<_LandingEndDrawer> {
  String? email;
  String? userUuidId;

  @override
  void initState() {
    super.initState();
    if (!widget.signedIn) return;
    if (widget.accountLoader != null) {
      widget.accountLoader!().then((account) {
        if (mounted && account != null) {
          setState(() {
            email = account.email;
            userUuidId = account.userUuidId;
          });
        }
      });
    } else {
      widget.emailLoader?.call().then((value) {
        if (mounted && value != null) setState(() => email = value);
      });
    }
  }

  Future<void> _openExternal(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final prefs = PreferencesScope.maybeOf(context);
    final double width = AsodyaSpacing.drawerWidthFor(
      MediaQuery.sizeOf(context).width,
    );

    void closeAnd(VoidCallback action) {
      Navigator.of(context).pop();
      action();
    }

    return Drawer(
      key: const Key('landing-drawer'),
      width: width,
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: AsodyaSpacing.mobileHeaderHeight,
              padding: const EdgeInsets.fromLTRB(Space.s16, 0, Space.s8, 0),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: p.divider)),
              ),
              child: Row(
                children: [
                  const AsodyaLogo(
                    AsodyaAppId.cortex,
                    size: Space.s24,
                    excludeFromSemantics: true,
                  ),
                  const SizedBox(width: Space.s8),
                  Expanded(
                    child: Text(
                      'Cortex',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyles.subtitle2.copyWith(color: p.text),
                    ),
                  ),
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      key: const Key('landing-drawer-close'),
                      tooltip: l.close,
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const AppIcon(AppIcons.close),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(Space.s12),
                children: [
                  ListTile(
                    key: const Key('menu-overview'),
                    leading: const AppIcon(AppIcons.overview),
                    title: Text(l.overview),
                    selected: widget.current.isOverviewFamily,
                    onTap: () => closeAnd(
                      () => widget.onSection(LandingSection.overview),
                    ),
                  ),
                  ListTile(
                    key: const Key('menu-downloads'),
                    leading: const AppIcon(AppIcons.download),
                    title: Text(l.downloads),
                    selected: widget.current == LandingSection.downloads,
                    onTap: () => closeAnd(
                      () => widget.onSection(LandingSection.downloads),
                    ),
                  ),
                  ListTile(
                    key: const Key('menu-about'),
                    leading: const AppIcon(AppIcons.info),
                    title: Text(l.about),
                    onTap: () => closeAnd(
                      () => unawaited(_openExternal(AppSettings.asodyaAboutUrl)),
                    ),
                  ),
                  ListTile(
                    key: const Key('menu-contact'),
                    leading: const AppIcon(AppIcons.support),
                    title: Text(l.contact),
                    onTap: () => closeAnd(
                      () => unawaited(
                        _openExternal(AppSettings.asodyaSupportUrl),
                      ),
                    ),
                  ),
                  const Divider(),
                  if (widget.signedIn) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.s12,
                        vertical: Space.s8,
                      ),
                      child: Row(
                        children: [
                          AccountAvatar(
                            email: email,
                            userUuidId: userUuidId,
                          ),
                          const SizedBox(width: Space.s12),
                          Expanded(
                            child: Text(
                              email ?? l.account,
                              key: const Key('landing-account-email'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyles.caption1.copyWith(
                                color: p.muted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    ListTile(
                      key: const Key('landing-profile'),
                      leading: const AppIcon(AppIcons.profile),
                      title: Text(l.profile),
                      onTap: () => closeAnd(
                        () => unawaited(
                          _openExternal(AppSettings.asodyaProfileUrl),
                        ),
                      ),
                    ),
                    ListTile(
                      key: const Key('landing-support'),
                      leading: const AppIcon(AppIcons.support),
                      title: Text(l.support),
                      onTap: () => closeAnd(
                        () => unawaited(
                          _openExternal(AppSettings.cortexSupportUrl),
                        ),
                      ),
                    ),
                    ListTile(
                      key: const Key('landing-log-out'),
                      leading: AppIcon(
                        AppIcons.logOut,
                        color: p.dangerForeground,
                      ),
                      title: Text(
                        l.logOut,
                        style: TextStyle(color: p.dangerForeground),
                      ),
                      onTap: () => closeAnd(widget.onLogOut),
                    ),
                  ] else
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: Space.s4),
                      child: SizedBox(
                        width: double.infinity,
                        child: AppButton.primary(
                          key: const Key('drawer-log-in'),
                          label: l.logIn,
                          size: ButtonSize.medium,
                          onPressed: () => closeAnd(widget.onSignIn),
                        ),
                      ),
                    ),
                  if (prefs != null) ...[
                    const Divider(),
                    ListenableBuilder(
                      listenable: prefs,
                      builder: (context, _) {
                        final isDark =
                            Theme.of(context).brightness == Brightness.dark;
                        final currentLang = Localizations.localeOf(
                          context,
                        ).languageCode;
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.s4,
                            vertical: Space.s8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              AsodyaLanguageSelector.segmented(
                                activeLanguageCode: currentLang,
                                options: AsodyaLanguageOption.defaults,
                                tooltip: l.language,
                                sectionLabel: l.language,
                                onSelected: (code) {
                                  final normalized = code.trim().toLowerCase();
                                  prefs.locale = normalized == 'pt'
                                      ? const Locale('pt', 'BR')
                                      : Locale(normalized);
                                },
                              ),
                              const SizedBox(height: Space.s8),
                              AsodyaThemeToggle.drawerRow(
                                lightLabel: l.lightChoice,
                                darkLabel: l.darkChoice,
                                onPressed: () => prefs.theme = isDark
                                    ? ThemeMode.light
                                    : ThemeMode.dark,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.s16,
                vertical: Space.s12,
              ),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: p.divider)),
              ),
              child: AsodyaVersionLabel(
                key: const Key('landing-drawer-version'),
                version: AppSettings.appVersion,
                deployedAt: AppSettings.deployedAt,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Text and visual side by side on tablet/desktop or stacked on compact mobile.
class _SideBySide extends StatelessWidget {
  const _SideBySide({
    required this.size,
    required this.text,
    required this.visual,
    this.flip = false,
  });
  final SizeClass size;
  final Widget text, visual;
  final bool flip;
  @override
  Widget build(BuildContext context) {
    if (size == SizeClass.compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          text,
          const SizedBox(height: Space.s24),
          visual,
        ],
      );
    }
    final gap = size == SizeClass.expanded ? Space.s48 : Space.s32;
    final children = [
      Expanded(flex: 3, child: text),
      SizedBox(width: gap),
      Expanded(flex: 2, child: visual),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: flip ? children.reversed.toList() : children,
    );
  }
}

/// Final CTA card with asymmetric `0px` top accent stripe (`AS3.RULE.02`).
class _FinalAction extends StatelessWidget {
  const _FinalAction({required this.size, required this.onSignIn});
  final SizeClass size;
  final VoidCallback onSignIn;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final line = Text(
      l.finalLine,
      style: TextStyles.title3.copyWith(color: p.text),
    );
    final button = AppButton.primary(label: l.startChat, onPressed: onSignIn);
    return AppCard(
      key: const Key('landing-final-action'),
      padding: const EdgeInsets.all(Space.s32),
      child: size == SizeClass.compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                line,
                const SizedBox(height: Space.s16),
                button,
              ],
            )
          : Row(
              children: [
                Expanded(child: line),
                const SizedBox(width: Space.s16),
                button,
              ],
            ),
    );
  }
}

/// Landing hero pairing Cortex copy and CLI quick-install with a transparent
/// floating Cyber 3D character (`C3D4_fluent`) and live Next-Token Selection demo.
class _Hero extends StatelessWidget {
  const _Hero({required this.size, required this.onSignIn});
  final SizeClass size;
  final VoidCallback onSignIn;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(
            l.heroTitle,
            style: size == SizeClass.expanded
                ? TextStyles.largeTitle
                : TextStyles.title1,
          ),
        ),
        const SizedBox(height: Space.s16),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            l.heroLead,
            style: TextStyles.body2.copyWith(color: p.text2),
          ),
        ),
        const SizedBox(height: Space.s24),
        AppButton.primary(
          key: const Key('start-chat'),
          label: l.startChat,
          onPressed: onSignIn,
        ),
        const SizedBox(height: Space.s24),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: const HeroInstallActions(),
        ),
      ],
    );

    final heroVisual = Center(
      key: const Key('hero-image'),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            AsodyaFloatingAvatar(
              castMember: AsodyaCastMember.teenager,
              pose: AsodyaCastPose.thinking,
              height: size == SizeClass.compact ? 236 : 272,
            ),
            SizedBox(width: size == SizeClass.compact ? Space.s8 : Space.s12),
            AsodyaFloatingAvatar(
              castMember: AsodyaCastMember.robotDog,
              pose: AsodyaCastPose.searching,
              height: size == SizeClass.compact ? 136 : 156,
            ),
          ],
        ),
      ),
    );

    const demo = LandingInspectionDemo();

    return Padding(
      padding: const EdgeInsets.only(top: Space.s40),
      child: size == SizeClass.compact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                text,
                const SizedBox(height: Space.s32),
                demo,
                const SizedBox(height: Space.s32),
                heroVisual,
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SideBySide(size: size, text: text, visual: heroVisual),
                const SizedBox(height: Space.s56),
                demo,
              ],
            ),
    );
  }
}

/// Sculptural Cyberpunk 3D icon badge paired to the active theme brightness.
class _CyberIconVisual extends StatelessWidget {
  const _CyberIconVisual({required this.iconId, this.size = 64});
  final AsodyaCyber3dIconId iconId;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ref = AsodyaCyber3dCatalog.resolveIconById(
      iconId,
      brightness: Theme.of(context).brightness,
    );
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        ref.assetPath,
        package: ref.packageName,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Core capability showcase using non-stretching asymmetric `0px` accent stripe
/// cards (`AS3.RULE.01`, `AS3.RULE.02`), sculptural Cyber 3D icons, and live `ChatDemo`.
class _What extends StatelessWidget {
  const _What({required this.size});
  final SizeClass size;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);

    Widget featureCard({
      required AsodyaCyber3dIconId iconId,
      required String title,
      required String body,
      required Widget preview,
    }) => AppCard(
      padding: const EdgeInsets.all(Space.s20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CyberIconVisual(iconId: iconId, size: 56),
          const SizedBox(height: Space.s16),
          Text(title, style: TextStyles.subtitle1.copyWith(color: p.text)),
          const SizedBox(height: Space.s8),
          Text(body, style: TextStyles.body1.copyWith(color: p.text2)),
          const SizedBox(height: Space.s16),
          preview,
        ],
      ),
    );

    final cards = [
      featureCard(
        iconId: AsodyaCyber3dIconId.folder,
        title: l.whatMemory,
        body: l.whatMemoryText,
        preview: Wrap(
          spacing: Space.s8,
          runSpacing: Space.s8,
          children: [
            const Chip(
              visualDensity: Controls.tagDensity,
              label: Text('tag: cortex'),
            ),
            Chip(
              visualDensity: Controls.tagDensity,
              label: Text(l.usedMemories(2)),
            ),
          ],
        ),
      ),
      featureCard(
        iconId: AsodyaCyber3dIconId.chart,
        title: l.whatWeb,
        body: l.whatWebText,
        preview: Wrap(
          spacing: Space.s8,
          runSpacing: Space.s8,
          children: [
            AppChip(label: l.webFast, selected: true, onSelected: (_) {}),
            AppChip(label: l.webMedium, onSelected: (_) {}),
            AppChip(label: l.webDeep, onSelected: (_) {}),
          ],
        ),
      ),
      featureCard(
        iconId: AsodyaCyber3dIconId.note,
        title: l.whatFiles,
        body: l.whatFilesText,
        preview: const Wrap(
          spacing: Space.s8,
          runSpacing: Space.s8,
          children: [
            Chip(
              visualDensity: Controls.tagDensity,
              avatar: AppIcon(AppIcons.file, size: IconSizes.small),
              label: Text('report.pdf'),
            ),
            Chip(
              visualDensity: Controls.tagDensity,
              avatar: AppIcon(AppIcons.activity, size: IconSizes.small),
              label: Text('note.ogg'),
            ),
          ],
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final maxW = constraints.maxWidth;
            final cols = size == SizeClass.expanded
                ? 3
                : size == SizeClass.medium
                ? 2
                : 1;
            final cardWidth = cols == 1
                ? math.min(maxW, AsodyaSpacing.cardDefaultMaxWidth)
                : math.min(
                    (maxW - Space.s16 * (cols - 1)) / cols,
                    AsodyaSpacing.cardDefaultMaxWidth,
                  );
            return Wrap(
              spacing: Space.s16,
              runSpacing: Space.s16,
              children: [
                for (final card in cards)
                  SizedBox(width: cardWidth, child: card),
              ],
            );
          },
        ),
        const SizedBox(height: Space.s40),
        _SideBySide(
          size: size,
          flip: true,
          text: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _CyberIconVisual(iconId: AsodyaCyber3dIconId.shield, size: 56),
              const SizedBox(height: Space.s16),
              Text(
                l.whatThinking,
                style: TextStyles.title3.copyWith(color: p.text),
              ),
              const SizedBox(height: Space.s8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Text(
                  l.whatThinkingText,
                  style: TextStyles.body2.copyWith(color: p.text2),
                ),
              ),
              const SizedBox(height: Space.s16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final r in [l.rolePlan, l.roleWork, l.roleCheck]) ...[
                    NoticeLine(message: '${l.stepThinking}: $r'),
                    const SizedBox(height: Space.s6),
                  ],
                ],
              ),
            ],
          ),
          visual: AppCard(
            key: const Key('landing-demo'),
            padding: const EdgeInsets.all(Space.s16),
            child: const ChatDemo(),
          ),
        ),
      ],
    );
  }
}

class _Memory extends StatelessWidget {
  const _Memory({required this.size});
  final SizeClass size;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Bullets([l.memoryScope, l.memorySearch, l.memoryPersonas]),
        const SizedBox(height: Space.s16),
        const ScopeTree(),
        const SizedBox(height: Space.s16),
        AppButton(
          key: const Key('hippocampus-link'),
          label: l.memoryRepo,
          icon: AppIcons.externalLink,
          onPressed: () => launchUrl(Uri.parse(hippocampusRepo)),
        ),
      ],
    );
    final right = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.example, style: TextStyles.caption1),
        const ExampleGraph(),
        const SizedBox(height: Space.s16),
        CodeSnippet(
          asset:
              'lib/presentation/frontend/assets/snippets/scoped_names.rs.txt',
          path: 'hippocampus/src/dal/local/scoped_graph.rs',
          caption: l.codeNames,
        ),
      ],
    );
    return size == SizeClass.expanded
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: left),
              const SizedBox(width: Space.s32),
              Expanded(child: right),
            ],
          )
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              left,
              const SizedBox(height: Space.s24),
              right,
            ],
          );
  }
}

class _Web extends StatelessWidget {
  const _Web();
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    final rows = [
      [l.webFast, '1', l.webFastPages, '0', l.seconds(15)],
      [l.webMedium, '3', l.webMediumPages, '1', l.seconds(30)],
      [l.webDeep, '4', l.webMediumPages, '2', l.seconds(60)],
    ];
    TableRow row(List<String> cells, {bool head = false}) => TableRow(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: p.divider)),
      ),
      children: [
        for (final c in cells)
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: Space.s8,
              horizontal: Space.s8,
            ),
            child: Text(
              c,
              style: head
                  ? TextStyles.caption1.copyWith(color: p.muted)
                  : TextStyles.body1,
            ),
          ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Table(
          key: const Key('web-table'),
          children: [
            row([
              l.webMode,
              l.webQueries,
              l.webPages,
              l.webDepth,
              l.webTime,
            ], head: true),
            for (final r in rows) row(r),
          ],
        ),
        const SizedBox(height: Space.s16),
        Text(l.webMethod, style: TextStyles.body2.copyWith(color: p.muted)),
        const SizedBox(height: Space.s16),
        CodeSnippet(
          asset: 'lib/presentation/frontend/assets/snippets/rrf.rs.txt',
          path: 'cortex_api/src/domain/services/search.rs',
          caption: l.codeRrf,
        ),
      ],
    );
  }
}

class _Research extends StatelessWidget {
  const _Research();
  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final group in [
          (AppLocalizations.of(context).engResearchContext, research.take(7)),
          (
            AppLocalizations.of(context).engResearchPrompts,
            research.skip(7).take(2),
          ),
          (AppLocalizations.of(context).engResearchReasoning, research.skip(9)),
        ]) ...[
          Padding(
            padding: const EdgeInsets.only(top: Space.s16, bottom: Space.s8),
            child: Text(group.$1, style: TextStyles.subtitle1),
          ),
          for (final (title, who, url) in group.$2)
            FoundationFocus(
              child: InkWell(
                onTap: () => launchUrl(Uri.parse(url)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.s4),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: title,
                          style: TextStyles.body1.copyWith(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                        TextSpan(
                          text: '  $who',
                          style: TextStyles.body1.copyWith(color: p.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _Faq extends StatelessWidget {
  const _Faq();
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    return Column(
      children: [
        for (final (q, a) in [
          (l.faqLoginQ, l.faqLoginA),
          (l.faqModelQ, l.faqModelA),
          (l.faqDataQ, l.faqDataA),
          (l.faqTempQ, l.faqTempA),
          (l.faqLangQ, l.faqLangA),
        ])
          ExpansionTile(
            title: Text(q, style: TextStyles.body2),
            shape: const Border(),
            childrenPadding: const EdgeInsets.only(
              left: Space.s16,
              right: Space.s16,
              bottom: Space.s16,
            ),
            expandedAlignment: Alignment.centerLeft,
            children: [
              Text(a, style: TextStyles.body1.copyWith(color: p.muted)),
            ],
          ),
      ],
    );
  }
}

class _Bullets extends StatelessWidget {
  const _Bullets(this.items);
  final List<String> items;
  @override
  Widget build(BuildContext context) {
    final p = Palette.from(context);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final i in items)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.s8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(
                      top:
                          (TextStyles.body2.fontSize! *
                                  TextStyles.body2.height! -
                              Space.s4) /
                          2,
                    ),
                    child: Container(
                      width: Space.s4,
                      height: Space.s4,
                      color: p.brandForeground1,
                    ),
                  ),
                  const SizedBox(width: Space.s12),
                  Expanded(child: Text(i, style: TextStyles.body2)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Canonical Asodya v3 public footer (`Privacy`, `Terms`, `Consent`, `Support`, `About`,
/// plus Rule 29 single-line [AsodyaVersionLabel]).
class _Footer extends StatelessWidget {
  const _Footer();

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = Palette.from(context);
    return Container(
      key: const Key('landing-footer'),
      margin: const EdgeInsets.only(top: Space.section),
      padding: const EdgeInsets.symmetric(vertical: Space.s24),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: p.divider)),
      ),
      child: Wrap(
        spacing: Space.s20,
        runSpacing: Space.s8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton(
            key: const Key('footer-privacy'),
            onPressed: () => unawaited(_open(AppSettings.asodyaPrivacyUrl)),
            child: Text(l.legalPrivacyShort),
          ),
          TextButton(
            key: const Key('footer-terms'),
            onPressed: () => unawaited(_open(AppSettings.asodyaTermsUrl)),
            child: Text(l.legalTermsShort),
          ),
          TextButton(
            key: const Key('footer-consent'),
            onPressed: () => unawaited(_open(AppSettings.asodyaConsentUrl)),
            child: Text(l.legalConsent),
          ),
          TextButton(
            key: const Key('footer-support'),
            onPressed: () => unawaited(_open(AppSettings.cortexSupportUrl)),
            child: Text(l.support),
          ),
          TextButton(
            key: const Key('footer-about'),
            onPressed: () => unawaited(_open(AppSettings.asodyaAboutUrl)),
            child: Text(l.about),
          ),
          TextButton(
            key: const Key('footer-hippocampus'),
            onPressed: () => unawaited(_open(hippocampusRepo)),
            child: const Text('Hippocampus'),
          ),
          AsodyaVersionLabel(
            key: const Key('footer-version'),
            version: AppSettings.appVersion,
            deployedAt: AppSettings.deployedAt,
          ),
        ],
      ),
    );
  }
}
