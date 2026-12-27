import 'package:asodya_ui/asodya_ui.dart';
import 'package:cortex/core/settings.dart';
import 'package:cortex/presentation/frontend/screens/landing/landing_page.dart';
import 'package:cortex/presentation/frontend/theme/tokens.dart';
import 'dart:io';
import 'package:cortex/dal/remote/auth_api_adapter.dart';
import 'package:cortex/domain/services/auth_service.dart';
import 'package:cortex/domain/services/session_controller.dart';
import 'package:cortex/domain/services/session_service.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/preferences.dart';
import 'package:cortex/presentation/frontend/router.dart';
import 'package:cortex/presentation/frontend/screens/landing/demo.dart';
import 'package:cortex/presentation/frontend/screens/landing/cli_install_section.dart';
import 'package:cortex/presentation/frontend/screens/landing/diagrams.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:cortex/presentation/frontend/widgets/common/buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class FakeAuth extends AuthService {
  FakeAuth() : super(AuthApiAdapter());
  final returns = <String?>[];
  var signOuts = 0;
  @override
  Future<void> signIn({String? returnPath}) async => returns.add(returnPath);
  @override
  Future<void> signOut() async => signOuts++;
}

Future<(GoRouter, FakeAuth)> pump(
  WidgetTester tester,
  String location, {
  Size size = const Size(1300, 900),
  Locale locale = const Locale('en'),
  double scale = 1,
  bool signedIn = false,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final session = SessionController(
    service: SessionService(cookieReader: () => signedIn ? 'csrf' : null),
  );
  await session.refresh();
  final auth = FakeAuth();
  final router = buildRouter(
    isNativeApp: false,
    session: session,
    auth: auth,
    initialLocation: location,
    emailLoader: () async => signedIn ? 'ana@example.com' : null,
    // Signed in tests open the app: a plain screen instead of live data.
    screen: signedIn ? (_, title) => Text('screen $title') : null,
  );
  await tester.pumpWidget(
    PreferencesScope(
      preferences: Preferences(),
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(scale),
            disableAnimations: scale > 1,
          ),
          child: child!,
        ),
        theme: cortexTheme(Brightness.dark),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await frames(tester);
  return (router, auth);
}

/// Demo and diagram timers never settle, so pump short frames.
Future<void> frames(WidgetTester tester) async {
  for (var i = 0; i < 20; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

String path(GoRouter r) => r.routerDelegate.currentConfiguration.uri.toString();

Widget demo({bool still = false}) => MaterialApp(
  theme: cortexTheme(Brightness.light),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: MediaQuery(
    data: MediaQueryData(disableAnimations: still),
    child: const Scaffold(
      body: SingleChildScrollView(
        child: ChatDemo(stepDelay: Duration(milliseconds: 100)),
      ),
    ),
  ),
);

void main() {
  test('CLI help points to canonical repository README and releases', () {
    expect(cliRepositoryUrl, 'https://github.com/wilsonborba/cortex_cli');
    expect(cliReadmeUrl, '$cliRepositoryUrl#readme');
    expect(cliReleasesUrl, '$cliRepositoryUrl/releases');
    expect(cliWebInstallerUrl, 'https://cortex.asodya.com/install.sh');
    expect(
      cliReleaseInstallCommand,
      'curl -fsSL https://cortex.asodya.com/install.sh | bash',
    );
    expect(
      cliSourceInstallCommand,
      contains('cargo install --locked --path .'),
    );
    expect(
      cliSourceInstallCommand,
      contains('git clone $cliRepositoryUrl.git'),
    );
  });

  for (final locale in [
    const Locale('en'),
    const Locale('pt', 'BR'),
    const Locale('th'),
  ]) {
    for (final width in [320.0, 390.0, 1440.0]) {
      testWidgets(
        'CLI help fits ${locale.languageCode} at ${width.toInt()}px',
        (tester) async {
          final (_, _) = await pump(
            tester,
            '/v1/home',
            size: Size(width, 1000),
            locale: locale,
            scale: 1.5,
          );
          final section = find.byKey(const Key('cli-install-section'));
          expect(section, findsOneWidget);
          final l = AppLocalizations.of(tester.element(section));
          expect(find.text(l.cliTitle), findsOneWidget);
          expect(find.text(l.cliIntro), findsOneWidget);
          expect(find.text(l.cliInstallTitle), findsOneWidget);
          expect(find.text(l.cliInstallDetail), findsOneWidget);
          expect(find.text(cliWebInstallerUrl), findsOneWidget);
          expect(
            find.byKey(const Key('cli-web-installer-url')),
            findsOneWidget,
          );
          expect(find.text(l.cliReleaseStatus), findsOneWidget);
          expect(find.text(l.cliProviderNote), findsOneWidget);
          expect(find.text(l.cliSignIn), findsOneWidget);
          final command = tester.widget<SelectableText>(
            find.byKey(const Key('cli-install-command-text')),
          );
          expect(command.data, cliReleaseInstallCommand);
          expect(find.byKey(const Key('cli-copy-command')), findsOneWidget);
          expect(find.byKey(const Key('cli-readme-link')), findsOneWidget);
          expect(find.byKey(const Key('cli-releases-link')), findsOneWidget);
          expect(
            find.byKey(const Key('android-install-section')),
            findsOneWidget,
          );
          expect(find.text(l.androidInstallTitle), findsOneWidget);
          expect(
            find.descendant(
              of: find.byKey(const Key('android-install-section')),
              matching: find.text(l.androidReleaseStatus),
            ),
            findsOneWidget,
          );
          final androidDownload = tester.widget<AppButton>(
            find.byKey(const Key('android-download')),
          );
          expect(androidDownload.onPressed, isNull);
          expect(find.byKey(const Key('android-install-help')), findsOneWidget);
          expect(tester.getRect(section).left, greaterThanOrEqualTo(0));
          expect(tester.getRect(section).right, lessThanOrEqualTo(width));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('visible CLI installer address opens the public shim URL', (
    tester,
  ) async {
    final launchedUrls = <String>[];
    const launcherChannel = MethodChannel('plugins.flutter.io/url_launcher');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      launcherChannel,
      (call) async {
        if (call.method == 'launch') {
          launchedUrls.add(
            (call.arguments as Map<Object?, Object?>)['url'] as String,
          );
        }
        return true;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        launcherChannel,
        null,
      ),
    );
    await pump(tester, '/v1/home', size: const Size(390, 844));
    final link = find.byKey(const Key('cli-web-installer-url'));
    await tester.ensureVisible(link);
    await tester.pump();
    await tester.tap(link);
    expect(launchedUrls, [cliWebInstallerUrl]);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Android help explains the released-app flow and links official guidance',
    (tester) async {
      final launchedUrls = <String>[];
      const launcherChannel = MethodChannel('plugins.flutter.io/url_launcher');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        launcherChannel,
        (call) async {
          if (call.method == 'launch') {
            launchedUrls.add(
              (call.arguments as Map<Object?, Object?>)['url'] as String,
            );
          }
          return true;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          launcherChannel,
          null,
        ),
      );
      await pump(tester, '/v1/home', size: const Size(390, 844));
      final help = find.byKey(const Key('android-install-help'));
      await tester.ensureVisible(help);
      await tester.pump();
      await tester.tap(help);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      final l = AppLocalizations.of(tester.element(find.byType(AlertDialog)));
      expect(find.text(l.androidHelpTitle), findsOneWidget);
      expect(find.text(l.androidHelpDetail), findsOneWidget);
      expect(find.text(l.androidOfficialHelp), findsOneWidget);
      expect(
        find.byKey(const Key('android-official-help-link')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('android-official-help-link')));
      expect(launchedUrls, [AndroidInstallSection.androidHelpUrl]);
      expect(tester.takeException(), isNull);
    },
  );

  for (final size in [const Size(390, 844), const Size(1440, 1200)]) {
    testWidgets(
      'installation actions are reachable by scrolling at ${size.width.toInt()}px',
      (tester) async {
        await pump(tester, '/v1/home', size: size);
        final cli = tester.getRect(
          find.byKey(const Key('cli-install-section')),
        );
        final android = tester.getRect(
          find.byKey(const Key('android-install-section')),
        );
        debugPrint(
          'INSTALL_SECTION_GEOMETRY width=${size.width} cli=$cli android=$android',
        );
        final help = find.byKey(const Key('android-install-help'));
        await tester.ensureVisible(help);
        await tester.pump();
        final helpRect = tester.getRect(help);
        expect(helpRect.top, greaterThanOrEqualTo(0));
        expect(helpRect.bottom, lessThanOrEqualTo(size.height));
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final (name, size) in [
    ('expanded', const Size(1300, 900)),
    ('compact', const Size(390, 844)),
  ]) {
    testWidgets('$name hero shows the install command and generic app download '
        'on the first screen', (tester) async {
      String? clipboardText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboardText =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pump(tester, '/v1/home', size: size);
      expect(find.byKey(const Key('see-how')), findsNothing);
      final copy = find.byKey(const Key('hero-copy-command'));
      final download = find.byKey(const Key('hero-app-download'));
      expect(
        tester
            .widget<SelectableText>(
              find.byKey(const Key('hero-install-command-text')),
            )
            .data,
        cliReleaseInstallCommand,
      );
      // Both actions are inside the first viewport, with no scrolling.
      expect(tester.getRect(copy).bottom, lessThanOrEqualTo(size.height));
      expect(tester.getRect(download).bottom, lessThanOrEqualTo(size.height));
      await tester.tap(copy);
      expect(clipboardText, cliReleaseInstallCommand);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('CLI install command copy button writes the full command', (
    tester,
  ) async {
    String? clipboardText;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          clipboardText =
              (call.arguments as Map<Object?, Object?>)['text'] as String?;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await pump(tester, '/v1/home');
    final copy = find.byKey(const Key('cli-copy-command'));
    await tester.ensureVisible(copy);
    await tester.pump();
    await tester.tap(copy);
    expect(clipboardText, cliReleaseInstallCommand);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'expanded header: canonical Asodya v3 links, menu preferences, Log in',
    (tester) async {
      final launchedUrls = <String>[];
      const launcherChannel = MethodChannel('plugins.flutter.io/url_launcher');
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        launcherChannel,
        (call) async {
          if (call.method == 'launch') {
            launchedUrls.add(
              (call.arguments as Map<Object?, Object?>)['url'] as String,
            );
          }
          return true;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          launcherChannel,
          null,
        ),
      );
      final (_, auth) = await pump(tester, '/v1/home');
      final header = find.byKey(const Key('landing-header'));
      expect(
        tester.getSize(header).height,
        AsodyaSpacing.publicDesktopTopBarHeight,
      );
      expect(find.byKey(const Key('brand-home-link')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('brand-home-link')),
          matching: find.text('Cortex'),
        ),
        findsOneWidget,
      );
      for (final name in ['overview', 'downloads', 'about', 'contact']) {
        expect(find.byKey(Key('link-$name')), findsOneWidget);
      }
      expect(
        find.descendant(of: header, matching: find.text('Log in')),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('link-about')));
      await tester.tap(find.byKey(const Key('link-contact')));
      expect(launchedUrls, [
        AppSettings.asodyaAboutUrl,
        AppSettings.asodyaSupportUrl,
      ]);
      // Desktop exposes separate language selector and theme toggle directly in top bar.
      expect(find.byKey(const Key('section-menu')), findsNothing);
      expect(find.byKey(AsodyaLanguageSelector.buttonKey), findsOneWidget);
      expect(find.byKey(AsodyaThemeToggle.buttonKey), findsOneWidget);
      // Canonical footer exposes Privacy, Terms, Consent, Support, About, and Rule 29 version stamp.
      for (final key in [
        'footer-privacy',
        'footer-terms',
        'footer-consent',
        'footer-support',
        'footer-about',
        'footer-version',
      ]) {
        expect(find.byKey(Key(key)), findsOneWidget);
      }
      final version = tester.widget<AsodyaVersionLabel>(
        find.byKey(const Key('footer-version')),
      );
      expect(version.formattedText, AppSettings.formattedVersionLabel);
      // Start a chat opens the SSO.
      await tester.tap(find.byKey(const Key('start-chat')));
      expect(auth.returns, ['/v1/chats']);
    },
  );

  testWidgets(
    'medium and compact collapse canonical links and preferences into right endDrawer',
    (tester) async {
      await pump(tester, '/v1/home', size: const Size(800, 900));
      expect(find.byKey(const Key('link-overview')), findsNothing);
      expect(find.byKey(const Key('section-menu')), findsOneWidget);
      expect(
        tester.getSize(find.byKey(const Key('landing-header'))).height,
        AsodyaSpacing.mobileHeaderHeight,
      );
      expect(find.byKey(const Key('landing-account')), findsNothing);
      expect(find.text('Log in'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('section-menu')));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const Key('landing-drawer'))).width,
        AsodyaSpacing.tabletDrawerWidth,
      );
      expect(tester.takeException(), isNull);

      final (router, _) = await pump(
        tester,
        '/v1/home',
        size: const Size(390, 800),
      );
      expect(find.byKey(const Key('link-overview')), findsNothing);
      expect(find.text('Log in'), findsNothing);
      expect(find.byKey(AsodyaThemeToggle.buttonKey), findsNothing);
      await tester.tap(find.byKey(const Key('section-menu')));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const Key('landing-drawer'))).width,
        AsodyaSpacing.mobileDrawerWidth,
      );
      expect(find.byKey(const Key('drawer-log-in')), findsOneWidget);
      expect(find.byKey(const Key('landing-drawer-version')), findsOneWidget);
      expect(find.byKey(AsodyaLanguageSelector.segmentedBarKey), findsOneWidget);
      expect(find.byKey(AsodyaThemeToggle.drawerRowKey), findsOneWidget);
      await tester.tap(find.byKey(const Key('menu-overview')));
      await frames(tester);
      expect(path(router), '/v1/home/overview');
      final faqTab = find.byKey(const Key('subtab-faq'));
      await tester.ensureVisible(faqTab);
      await frames(tester);
      await tester.tap(faqTab);
      await frames(tester);
      expect(path(router), '/v1/home/faq');
    },
  );

  group('with a session (#75)', () {
    testWidgets('expanded header shows the account avatar, not Log in', (
      tester,
    ) async {
      final (router, auth) = await pump(tester, '/v1/home', signedIn: true);
      final header = find.byKey(const Key('landing-header'));
      expect(
        find.descendant(of: header, matching: find.text('Log in')),
        findsNothing,
      );
      expect(find.byKey(const Key('landing-account')), findsOneWidget);
      // The avatar shows the first letter of the email.
      expect(
        find.descendant(
          of: find.byKey(const Key('landing-account')),
          matching: find.text('A'),
        ),
        findsOneWidget,
      );
      // Start a chat opens the chats with no new login.
      await tester.tap(find.byKey(const Key('start-chat')));
      await frames(tester);
      expect(path(router), '/v1/chats');
      expect(auth.returns, isEmpty);
    });

    testWidgets('the account menu shows the email and logs out', (
      tester,
    ) async {
      final (_, auth) = await pump(tester, '/v1/home', signedIn: true);
      await tester.tap(find.byKey(const Key('landing-account')));
      await tester.pumpAndSettle();
      expect(find.text('ana@example.com'), findsOneWidget);
      await tester.tap(find.byKey(const Key('landing-log-out')));
      await tester.pumpAndSettle();
      expect(auth.signOuts, 1);
      expect(auth.returns, isEmpty);
    });

    testWidgets('compact: top bar keeps strictly 2 elements and drawer holds account/logout', (
      tester,
    ) async {
      for (final page in [
        '/v1/home',
        '/v1/home/how-it-works',
        '/v1/home/memory',
        '/v1/home/engineering',
        '/v1/home/faq',
      ]) {
        await tester.pumpWidget(const SizedBox());
        await pump(tester, page, size: const Size(390, 800), signedIn: true);
        expect(find.text('Log in'), findsNothing, reason: page);
        expect(
          find.byKey(const Key('landing-account')),
          findsNothing,
          reason: page,
        );
        expect(
          find.byKey(const Key('section-menu')),
          findsOneWidget,
          reason: page,
        );
        expect(tester.takeException(), isNull, reason: page);
      }
      await tester.tap(find.byKey(const Key('section-menu')));
      await tester.pumpAndSettle();
      expect(find.text('ana@example.com'), findsOneWidget);
      expect(find.byKey(const Key('landing-log-out')), findsOneWidget);
    });

    testWidgets('the final card opens the chats', (tester) async {
      final (router, auth) = await pump(tester, '/v1/home', signedIn: true);
      final card = find.byKey(const Key('landing-final-action'));
      final button = find.descendant(
        of: card,
        matching: find.text('Start a chat'),
      );
      await tester.ensureVisible(button);
      await frames(tester);
      await tester.tap(button);
      await frames(tester);
      expect(path(router), '/v1/chats');
      expect(auth.returns, isEmpty);
    });
  });

  testWidgets('without a session Log in and Start a chat open the login', (
    tester,
  ) async {
    final (_, auth) = await pump(tester, '/v1/home');
    expect(find.byKey(const Key('landing-account')), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('landing-header')),
        matching: find.text('Log in'),
      ),
    );
    await tester.tap(find.byKey(const Key('start-chat')));
    expect(auth.returns, ['/v1/chats', '/v1/chats']);
  });

  testWidgets('overview subtabs and canonical aliases isolate each subject', (
    tester,
  ) async {
    final (router, _) = await pump(tester, '/v1/home');
    await tester.tap(find.byKey(const Key('link-overview')));
    await frames(tester);
    expect(path(router), '/v1/home/overview');
    for (final (tab, target, title) in [
      ('howItWorks', '/v1/home/how-it-works', 'How one request works'),
      ('memory', '/v1/home/memory', 'Memory with Hippocampus'),
      ('engineering', '/v1/home/engineering', 'Engineering'),
      ('faq', '/v1/home/faq', 'FAQ'),
    ]) {
      await tester.tap(find.byKey(Key('subtab-$tab')));
      await frames(tester);
      expect(path(router), target);
      for (final other in [
        'How one request works',
        'Memory with Hippocampus',
        'AI chat workspace',
      ]) {
        if (other != title) {
          expect(find.text(other), findsNothing, reason: '$tab -> $other');
        }
      }
      final y = tester.getTopLeft(find.text(title).last).dy;
      expect(y, inInclusiveRange(0, 900), reason: tab);
    }
    await tester.tap(find.byKey(const Key('brand-home-link')));
    await frames(tester);
    expect(path(router), '/v1/home');
    router.go('/overview');
    await frames(tester);
    expect(path(router), '/v1/home/overview');
    router.go('/downloads');
    await frames(tester);
    expect(path(router), '/v1/home/downloads');
  });

  testWidgets('a direct FAQ path opens only the FAQ subject', (tester) async {
    await pump(tester, '/v1/home/faq');
    expect(
      tester.getTopLeft(find.text('Do I need an account?')).dy,
      inInclusiveRange(0, 900),
    );
  });

  testWidgets('public routes isolate their subjects in EN, PT-BR and TH', (
    tester,
  ) async {
    for (final locale in [
      const Locale('en'),
      const Locale('pt', 'BR'),
      const Locale('th'),
    ]) {
      final l = await AppLocalizations.delegate.load(locale);
      final subjects = {
        '/v1/home': [l.heroTitle, l.whatTitle],
        '/v1/home/how-it-works': [l.pipelineTitle, l.webTitle, l.liveTitle],
        '/v1/home/memory': [l.memoryTitle],
        '/v1/home/engineering': [l.engTitle, l.researchTitle, l.securityTitle],
        '/v1/home/faq': [l.faq],
      };
      for (final route in subjects.entries) {
        await tester.pumpWidget(const SizedBox());
        await pump(
          tester,
          route.key,
          locale: locale,
          size: const Size(390, 800),
        );
        final body = find.descendant(
          of: find.byWidgetPredicate(
            (widget) => widget is Semantics && widget.properties.header == true,
          ),
          matching: find.byType(Text),
        );
        final text = tester.widgetList<Text>(body).map((w) => w.data).toList();
        for (final subject in subjects.entries) {
          for (final heading in subject.value) {
            expect(
              text.contains(heading),
              subject.key == route.key,
              reason: '$locale ${route.key}: $heading',
            );
          }
        }
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('the demo replays each of the 4 prompts', (tester) async {
    await tester.pumpWidget(demo());
    for (final kind in DemoKind.values) {
      await tester.tap(find.byKey(Key('demo-${kind.name}')));
      await tester.pump();
      expect(
        find.byKey(const Key('demo-answer')),
        findsNothing,
        reason: '${kind.name} replays from the start',
      );
      await tester.pump(const Duration(seconds: 1));
      expect(
        find.byKey(const Key('demo-answer')),
        findsOneWidget,
        reason: kind.name,
      );
    }
    expect(find.text('Example'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('demo geometry stays still during replay and prompt changes', (
    tester,
  ) async {
    for (final locale in [
      const Locale('en'),
      const Locale('pt', 'BR'),
      const Locale('th'),
    ]) {
      for (final width in [390.0, 1300.0]) {
        await tester.pumpWidget(const SizedBox());
        await pump(tester, '/v1/home', locale: locale, size: Size(width, 900));
        final card = find.byKey(const Key('chat-demo'));
        final original = tester.getSize(card);
        for (final kind in DemoKind.values) {
          await tester.ensureVisible(find.byKey(Key('demo-${kind.name}')));
          await tester.tap(find.byKey(Key('demo-${kind.name}')));
          for (var frame = 0; frame < 9; frame++) {
            await tester.pump(const Duration(milliseconds: 400));
            expect(
              tester.getSize(card),
              original,
              reason: '$locale $width $kind',
            );
          }
        }
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('with Reduce Motion the demo shows the end state at once', (
    tester,
  ) async {
    await tester.pumpWidget(demo(still: true));
    for (final kind in DemoKind.values) {
      await tester.tap(find.byKey(Key('demo-${kind.name}')));
      await tester.pump();
      expect(
        find.byKey(const Key('demo-answer')),
        findsOneWidget,
        reason: kind.name,
      );
    }
  });

  testWidgets(
    'pipeline: active stage moves, Pause/Play; static with Reduce Motion',
    (tester) async {
      Widget pipeline(bool still) => MaterialApp(
        theme: cortexTheme(Brightness.dark),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: const Scaffold(
            body: PipelineDiagram(interval: Duration(milliseconds: 100)),
          ),
        ),
      );
      await tester.pumpWidget(pipeline(false));
      expect(find.text('Pause'), findsOneWidget);
      await tester.tap(find.byKey(const Key('pipeline-toggle')));
      await tester.pump();
      expect(find.text('Play'), findsOneWidget);
      await tester.pumpWidget(pipeline(true));
      await tester.pump();
      expect(find.byKey(const Key('pipeline-toggle')), findsNothing);
      expect(find.text('1. Accept'), findsOneWidget);
      expect(find.text('6. Save'), findsOneWidget);
    },
  );

  testWidgets('static thinking example roles use EN, PT-BR and TH', (
    tester,
  ) async {
    for (final locale in [
      const Locale('en'),
      const Locale('pt', 'BR'),
      const Locale('th'),
    ]) {
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        '/v1/home',
        locale: locale,
        size: const Size(1300, 900),
      );
      final l = await AppLocalizations.delegate.load(locale);
      for (final role in [l.rolePlan, l.roleWork, l.roleCheck]) {
        expect(find.text('${l.stepThinking}: $role'), findsOneWidget);
      }
      if (locale.languageCode != 'en') {
        for (final role in ['plan', 'work', 'check']) {
          expect(find.text('${l.stepThinking}: $role'), findsNothing);
        }
      }
    }
  });

  testWidgets('landing header fits three locales and widths at 200 percent', (
    tester,
  ) async {
    for (final locale in [
      const Locale('en'),
      const Locale('pt', 'BR'),
      const Locale('th'),
    ]) {
      for (final width in [390.0, 800.0, 1300.0]) {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        await tester.pumpWidget(const SizedBox());
        var selected = false;
        await tester.pumpWidget(
          PreferencesScope(
            preferences: Preferences(),
            child: MaterialApp(
              locale: locale,
              theme: cortexTheme(Brightness.dark),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(2)),
                child: child!,
              ),
              home: Scaffold(
                body: LandingHeader(
                  size: SizeClass.of(width),
                  onSignIn: () {},
                  onSection: (_) => selected = true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: '$locale $width');
        expect(
          tester.getSize(find.byKey(const Key('landing-header'))).height,
          width >= AsodyaSpacing.desktopMinWidth
              ? AsodyaSpacing.publicDesktopTopBarHeight
              : AsodyaSpacing.mobileHeaderHeight,
        );
        final l = await AppLocalizations.delegate.load(locale);
        if (width > 1000) {
          expect(find.text(l.logIn), findsOneWidget);
          final target = find.byKey(const Key('link-downloads'));
          await tester.ensureVisible(target);
          await tester.tap(target);
          await tester.pumpAndSettle();
          expect(selected, isTrue);
        } else {
          expect(find.text(l.logIn), findsNothing);
          expect(find.byKey(const Key('section-menu')), findsOneWidget);
        }
      }
    }
    tester.view.reset();
  });

  testWidgets(
    'full landing final action fits and works at 200 percent in all locales',
    (tester) async {
      for (final locale in [
        const Locale('en'),
        const Locale('pt', 'BR'),
        const Locale('th'),
      ]) {
        for (final width in [390.0, 800.0, 1300.0]) {
          await tester.pumpWidget(const SizedBox());
          final (_, auth) = await pump(
            tester,
            '/v1/home',
            locale: locale,
            size: Size(width, 900),
            scale: 2,
          );
          expect(tester.takeException(), isNull, reason: '$locale $width');
          final l = await AppLocalizations.delegate.load(locale);
          final button = find.descendant(
            of: find.byKey(const Key('landing-final-action')),
            matching: find.text(l.startChat),
          );
          await tester.ensureVisible(button);
          await tester.tap(button);
          await frames(tester);
          expect(auth.returns, ['/v1/chats']);
          expect(
            tester.takeException(),
            isNull,
            reason: '$locale $width final action',
          );
        }
      }
    },
  );

  for (final width in [390.0, 1440.0]) {
    testWidgets(
      'Downloads navigation exposes individual Apple systems at $width',
      (tester) async {
        final (router, _) = await pump(
          tester,
          '/v1/home',
          size: Size(width, 1000),
        );
        if (width < 1000) {
          await tester.tap(find.byKey(const Key('section-menu')));
          await frames(tester);
          await tester.tap(find.byKey(const Key('menu-downloads')));
        } else {
          await tester.tap(find.byKey(const Key('link-downloads')));
        }
        await frames(tester);
        expect(path(router), '/v1/home/downloads');
        expect(find.text('iPhone / iOS'), findsOneWidget);
        expect(find.text('iPad / iPadOS'), findsOneWidget);
        expect(find.byKey(const Key('cli-install-section')), findsOneWidget);
        expect(find.byKey(const Key('apple-download-ios')), findsOneWidget);
        expect(find.byKey(const Key('apple-download-ipados')), findsOneWidget);
        expect(tester.takeException(), isNull);
        router.go('/v1/home');
        await frames(tester);
        router.go('/v1/home/downloads');
        await frames(tester);
        expect(path(router), '/v1/home/downloads');
        expect(find.text('iPad / iPadOS'), findsOneWidget);
      },
    );
  }

  test('all six CLI archives stay on the app-scoped gateway transport', () {
    for (final platform in CliInstallPlatform.values) {
      for (final arm64 in [true, false]) {
        final uri = cliBinaryDownload(platform, arm64: arm64);
        expect(uri.origin, 'https://api.asodya.com');
        expect(
          uri.path,
          '/apps/cortex/v1/downloads/cli/${platform.name}-${arm64 ? 'arm64' : 'x64'}/tar.gz',
        );
      }
    }
    expect(
      cliReleaseInstallCommand,
      'curl -fsSL https://cortex.asodya.com/install.sh | bash',
    );
  });

  test('CREDITS.md exists and documents asodya_ui v3 visual assets', () {
    final credits = File(
      'lib/presentation/frontend/assets/CREDITS.md',
    ).readAsStringSync();
    expect(credits, contains('Adobe Spectrum 2'));
    expect(credits, contains('asodya_ui'));
  });

  for (final size in const [
    Size(390, 844),
    Size(768, 1024),
    Size(1440, 900),
  ]) {
    testWidgets(
      'AS3.CHROME.MATRIX.01 public chrome at ${size.width.toInt()}x${size.height.toInt()} preserves VR hero',
      (tester) async {
        await pump(tester, '/v1/home', size: size);
        final header = find.byKey(const Key('landing-header'));
        final bool isDesktop = AsodyaSpacing.isDesktop(size.width);
        expect(
          tester.getSize(header).height,
          isDesktop
              ? AsodyaSpacing.publicDesktopTopBarHeight
              : AsodyaSpacing.mobileHeaderHeight,
        );
        final heroAvatars = tester
            .widgetList<AsodyaFloatingAvatar>(find.byType(AsodyaFloatingAvatar))
            .toList();
        expect(heroAvatars, hasLength(2));
        expect(heroAvatars[0].castMember, AsodyaCastMember.teenager);
        expect(heroAvatars[1].castMember, AsodyaCastMember.robotDog);
        if (isDesktop) {
          expect(find.byKey(const Key('section-menu')), findsNothing);
          expect(find.byKey(AsodyaLanguageSelector.buttonKey), findsOneWidget);
          expect(find.byKey(AsodyaThemeToggle.buttonKey), findsOneWidget);
        } else {
          expect(find.byKey(const Key('section-menu')), findsOneWidget);
          expect(find.byKey(AsodyaLanguageSelector.buttonKey), findsNothing);
          expect(find.byKey(AsodyaThemeToggle.buttonKey), findsNothing);
          expect(find.text('Log in'), findsNothing);
          await tester.tap(find.byKey(const Key('section-menu')));
          await tester.pumpAndSettle();
          final drawerRect = tester.getRect(
            find.byKey(const Key('landing-drawer')),
          );
          expect(drawerRect.width, AsodyaSpacing.drawerWidthFor(size.width));
          expect(drawerRect.right, closeTo(size.width, 0.5));
          expect(
            find.byKey(const Key('landing-drawer-close')),
            findsOneWidget,
          );
        }
        expect(tester.takeException(), isNull);
      },
    );
  }
}
