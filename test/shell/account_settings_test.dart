import 'dart:convert';
import 'package:asodya_ui/asodya_ui.dart';
import 'package:cortex/core/settings.dart';
import 'package:cortex/dal/local/ui_preferences.dart';
import 'package:cortex/dal/remote/auth_api_adapter.dart';
import 'package:cortex/domain/services/auth_service.dart';
import 'package:cortex/domain/services/session_controller.dart';
import 'package:cortex/domain/services/session_service.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/preferences.dart';
import 'package:cortex/presentation/frontend/router.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class FakeAuth extends AuthService {
  FakeAuth() : super(AuthApiAdapter());
  @override
  Future<void> signIn({String? returnPath}) async {}
}

class Store extends UiPreferenceStore {
  final values = <String, String>{};
  bool unavailable = false;
  @override
  String? read(String key) {
    if (unavailable) throw StateError('Unavailable test storage');
    return values[key];
  }

  @override
  void write(String key, String value) {
    if (unavailable) throw StateError('Unavailable test storage');
    values[key] = value;
  }
}

Future<(GoRouter, Preferences)> show(
  WidgetTester tester,
  double width, {
  String? email,
  bool signedIn = true,
}) async {
  tester.view.physicalSize = Size(width, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final preferences = Preferences(store: Store());
  final session = SessionController(
    service: SessionService(
      cookieReader: () => signedIn ? 'synthetic-session' : null,
    ),
  );
  await session.refresh();
  final router = buildRouter(
    isNativeApp: false,
    session: session,
    auth: FakeAuth(),
    emailLoader: () async => email,
    initialLocation: '/v1/chats',
    screen: (_, _) => const Text('Synthetic screen'),
  );
  await tester.pumpWidget(
    PreferencesScope(
      preferences: preferences,
      child: ListenableBuilder(
        listenable: preferences,
        builder: (_, _) => MaterialApp.router(
          debugShowCheckedModeBanner: false,
          routerConfig: router,
          locale: preferences.locale,
          theme: cortexTheme(
            preferences.theme == ThemeMode.light
                ? Brightness.light
                : Brightness.dark,
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    ),
  );
  // The sign in page spinner repeats: pump frames there instead of settling.
  if (signedIn) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 500));
  }
  addTearDown(router.dispose);
  addTearDown(session.dispose);
  addTearDown(preferences.dispose);
  return (router, preferences);
}

void main() {
  test(
    'preferences survive reload and handle corrupt or unavailable storage',
    () {
      final store = Store();
      final first = Preferences(store: store)
        ..theme = ThemeMode.dark
        ..locale = const Locale('pt', 'BR')
        ..collapsed = true;
      final second = Preferences(store: store);
      expect(second.theme, ThemeMode.dark);
      expect(second.locale, const Locale('pt', 'BR'));
      expect(second.collapsed, isTrue);
      store.values['cortex.ui.theme'] = 'invalid';
      store.values['cortex.ui.locale'] = 'invalid';
      final corrupt = Preferences(store: store);
      expect(corrupt.theme, ThemeMode.system);
      expect(corrupt.locale, isNull);
      store.unavailable = true;
      final blocked = Preferences(store: store)..theme = ThemeMode.light;
      expect(blocked.locale, isNull);
      for (final prefs in [first, second, corrupt, blocked]) {
        prefs.dispose();
      }
    },
  );
  test(
    'gateway adapter reads email and user_uuid_id for shared avatar URL',
    () async {
      final adapter = AuthApiAdapter(
        apiForAppsBaseUrl: 'https://gateway.test',
        httpClient: MockClient((request) async {
          expect(request.url.path, '/user/info/v1/');
          return http.Response(
            jsonEncode({
              'data': {
                'email': 'reader@example.test',
                'user_uuid_id': '0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e0f',
                'full_name': 'Synthetic ignored value',
              },
            }),
            200,
          );
        }),
      );
      expect(await adapter.currentEmail(), 'reader@example.test');
      final account = await adapter.currentAccount();
      expect(account?.email, 'reader@example.test');
      expect(account?.userUuidId, '0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e0f');
      expect(
        AppSettings.userAvatarUrl(account!.userUuidId!),
        'https://api.asodya.com/user/avatar/v1/0190d3c6-1b2c-7a3d-8e4f-5a6b7c8d9e0f',
      );
      final failed = AuthApiAdapter(
        httpClient: MockClient((_) async => http.Response('{}', 503)),
      );
      expect(await failed.currentEmail(), isNull);
      expect(await failed.currentAccount(), isNull);
    },
  );
  testWidgets(
    'sidebar and rail open canonical Support and Profile portal links',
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
      await show(tester, 1300, email: 'reader@example.test');
      await tester.tap(find.byKey(const Key('nav-support')));
      await tester.tap(find.byKey(const Key('nav-profile')));
      await tester.pump();
      expect(launchedUrls, [
        AppSettings.cortexSupportUrl,
        AppSettings.asodyaProfileUrl,
      ]);
      await tester.tap(find.byKey(const Key('account-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('menu-profile')), findsOneWidget);
      expect(find.byKey(const Key('menu-support')), findsOneWidget);
      expect(find.byKey(const Key('menu-consent')), findsOneWidget);
      expect(find.byType(AsodyaVersionLabel), findsOneWidget);
    },
  );
  for (final width in [390.0, 800.0, 1300.0]) {
    testWidgets('account footer and long email at $width', (tester) async {
      await show(
        tester,
        width,
        email: 'synthetic.long.account.for.layout.review@example.test',
      );
      if (width < 1024) {
        await tester.tap(find.byKey(const Key('drawer-button')));
        await tester.pumpAndSettle();
      }
      expect(find.byKey(const Key('account-button')), findsOneWidget);
      expect(find.byKey(const Key('account-email')), findsOneWidget);
      await tester.tap(find.byKey(const Key('account-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('account-email')), findsOneWidget);
      expect(find.byKey(const Key('theme-switch')), findsOneWidget);
      expect(find.byKey(const Key('language-switch')), findsOneWidget);
      expect(find.byKey(const Key('menu-terms-of-service')), findsOneWidget);
      expect(find.byKey(const Key('menu-privacy-policy')), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('theme-switch')), findsNothing);
      expect(find.byKey(const Key('account-email')), findsOneWidget);
    });
  }
  testWidgets('account fallback, live preferences, settings and browser Back', (
    tester,
  ) async {
    final (router, preferences) = await show(tester, 1300);
    expect(find.text('Account'), findsOneWidget);
    final trigger = tester.widget<TextButton>(
      find.byKey(const Key('account-button')),
    );
    trigger.focusNode!.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Light'));
    await tester.pumpAndSettle();
    expect(preferences.theme, ThemeMode.light);
    // The switches keep the menu open; the language switch sets the locale.
    expect(find.byKey(const Key('theme-switch')), findsOneWidget);
    await tester.tap(find.text('PT'));
    await tester.pumpAndSettle();
    expect(preferences.locale, const Locale('pt', 'BR'));
    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();
    expect(preferences.locale, const Locale('en'));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(trigger.focusNode!.hasFocus, isTrue);
    router.push('/v1/settings');
    await tester.pumpAndSettle();
    expect(
      find.text('These choices are saved in this browser.'),
      findsOneWidget,
    );
    // No app style back arrow; browser Back returns to the chat.
    expect(find.byType(BackButton), findsNothing);
    router.pop();
    await tester.pumpAndSettle();
    expect(router.routeInformationProvider.value.uri.path, '/v1/chats');
  });
  testWidgets('settings requires an authenticated session', (tester) async {
    final (router, _) = await show(tester, 1300, signedIn: false);
    router.go('/v1/settings');
    await tester.pump(const Duration(milliseconds: 500));
    expect(router.routeInformationProvider.value.uri.path, '/v1/login');
  });

  testWidgets(
    'AS3.CHROME.MATRIX.01 workspace chrome keeps desktop top bar minimal and <1024px as 2-element bar + right endDrawer',
    (tester) async {
      final (_, preferences) = await show(tester, 1440);
      final chrome = find.byKey(const Key('workspace-desktop-chrome'));
      expect(chrome, findsOneWidget);
      expect(tester.getSize(chrome).height, 56.0);
      expect(find.byKey(AsodyaLanguageSelector.buttonKey), findsNothing);
      expect(find.byKey(AsodyaThemeToggle.buttonKey), findsNothing);
      expect(find.byKey(const Key('drawer-button')), findsNothing);

      // Theme & Language switching live in the bottom-left expandable AccountMenu.
      await tester.tap(find.byKey(const Key('account-button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Dark'));
      await tester.pumpAndSettle();
      expect(preferences.theme, ThemeMode.dark);
      await tester.tap(find.text('TH'));
      await tester.pumpAndSettle();
      expect(preferences.locale, const Locale('th'));

      // Check Mobile (390px) and Tablet Option A (768px): ZERO tablet rail, 56px 2-element top bar + right endDrawer.
      for (final width in [390.0, 768.0]) {
        await show(tester, width);
        expect(find.byKey(const Key('rail')), findsNothing);
        expect(find.byKey(const Key('sidebar')), findsNothing);
        expect(find.byKey(const Key('drawer-button')), findsOneWidget);
        expect(tester.getSize(find.byType(AppBar)).height, 56.0);
        await tester.tap(find.byKey(const Key('drawer-button')));
        await tester.pumpAndSettle();
        final drawerRect = tester.getRect(
          find.byKey(const Key('workspace-drawer')),
        );
        expect(drawerRect.width, width == 390.0 ? 288.0 : 300.0);
        expect(drawerRect.right, closeTo(width, 0.5));
        expect(find.byKey(const Key('drawer-version-label')), findsOneWidget);
      }
    },
  );
}
