import 'dart:async';
import 'dart:convert';

import 'package:cortex/core/settings.dart';
import 'package:cortex/dal/remote/android_download_api.dart';
import 'package:cortex/dal/remote/auth_api_adapter.dart';
import 'package:cortex/domain/services/auth_service.dart';
import 'package:cortex/domain/services/session_controller.dart';
import 'package:cortex/domain/services/session_service.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/preferences.dart';
import 'package:cortex/presentation/frontend/router.dart';
import 'package:cortex/presentation/frontend/screens/landing/cli_install_section.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:cortex/presentation/frontend/widgets/common/buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class _TestAuth extends AuthService {
  _TestAuth() : super(AuthApiAdapter());

  @override
  Future<void> signIn({String? returnPath}) async {}

  @override
  Future<void> signOut() async {}
}

Widget _wrapSection(Widget child) {
  return MaterialApp(
    theme: cortexTheme(Brightness.dark),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  test(
    'resolveDownloadUri allows only the canonical API for Apps APK route',
    () {
      expect(
        HttpAndroidDownloadApi.resolveDownloadUri(
          AppSettings.apiForAppsBaseUrl,
          '/apps/cortex/v1/downloads/android/apk',
        )?.toString(),
        'https://api.asodya.com/apps/cortex/v1/downloads/android/apk',
      );
      expect(
        HttpAndroidDownloadApi.resolveDownloadUri(
          AppSettings.apiForAppsBaseUrl,
          'https://github.com/wilsonborba/cortex_cli/releases/latest',
        ),
        isNull,
      );
      expect(
        HttpAndroidDownloadApi.resolveDownloadUri(
          AppSettings.apiForAppsBaseUrl,
          '/media/direct-fsm-key',
        ),
        isNull,
      );
    },
  );

  test(
    'HttpAndroidDownloadApi parses availability and fails closed on errors',
    () async {
      final okClient = MockClient((request) async {
        expect(
          request.url.toString(),
          'https://api.asodya.com/apps/cortex/v1/downloads/android',
        );
        return http.Response(
          jsonEncode({
            'message': 'Android APK availability',
            'data': {
              'available': true,
              'version': '2.3.2+1',
              'filename': 'cortex-2.3.2+1-release.apk',
              'size_bytes': 123456,
              'sha256': 'a' * 64,
              'download_path': '/apps/cortex/v1/downloads/android/apk',
            },
          }),
          200,
        );
      });
      final avail = await HttpAndroidDownloadApi(
        client: okClient,
      ).fetchAvailability();
      expect(avail.available, isTrue);
      expect(avail.version, '2.3.2+1');
      expect(avail.sizeBytes, 123456);
      expect(avail.sha256, 'a' * 64);
      expect(
        avail.downloadUri.toString(),
        'https://api.asodya.com/apps/cortex/v1/downloads/android/apk',
      );

      final errClient = MockClient(
        (_) async => http.Response('unavailable', 503),
      );
      final unavail = await HttpAndroidDownloadApi(
        client: errClient,
      ).fetchAvailability();
      expect(unavail.available, isFalse);
      expect(unavail.error, isTrue);
      expect(unavail.downloadUri, isNull);
    },
  );

  testWidgets(
    'AndroidInstallSection keeps download disabled when unavailable',
    (tester) async {
      await tester.pumpWidget(
        _wrapSection(
          AndroidInstallSection(
            key: const ValueKey('unavailable-fixture'),
            availabilityLoader: () async =>
                const AndroidDownloadAvailability.unavailable(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final disabled = tester.widget<AppButton>(
        find.byKey(const Key('android-download')),
      );
      expect(disabled.onPressed, isNull);
    },
  );

  testWidgets(
    'AndroidInstallSection keeps download disabled while loading until available resolves',
    (tester) async {
      final pending = Completer<AndroidDownloadAvailability>();
      final target = Uri.parse(
        'https://api.asodya.com/apps/cortex/v1/downloads/android/apk',
      );
      await tester.pumpWidget(
        _wrapSection(
          AndroidInstallSection(
            key: const ValueKey('loading-fixture'),
            availabilityLoader: () => pending.future,
          ),
        ),
      );
      await tester.pump();
      final whileLoading = tester.widget<AppButton>(
        find.byKey(const Key('android-download')),
      );
      expect(whileLoading.onPressed, isNull);

      pending.complete(
        AndroidDownloadAvailability(
          available: true,
          version: '2.3.2+1',
          filename: 'cortex-2.3.2+1-release.apk',
          sizeBytes: 123456,
          downloadUri: target,
        ),
      );
      await tester.pumpAndSettle();
      final resolved = tester.widget<AppButton>(
        find.byKey(const Key('android-download')),
      );
      expect(resolved.onPressed, isNotNull);
    },
  );

  testWidgets(
    'AndroidInstallSection keeps download disabled when gateway returns 503',
    (tester) async {
      final errClient = MockClient(
        (_) async => http.Response('unavailable', 503),
      );
      await tester.pumpWidget(
        _wrapSection(
          AndroidInstallSection(
            key: const ValueKey('error-fixture'),
            availabilityLoader: () =>
                HttpAndroidDownloadApi(client: errClient).fetchAvailability(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = tester.widget<AppButton>(
        find.byKey(const Key('android-download')),
      );
      expect(button.onPressed, isNull);
    },
  );

  testWidgets('hero install actions download the release when available', (
    tester,
  ) async {
    final launched = <Uri>[];
    final target = Uri.parse(
      'https://api.asodya.com/apps/cortex/v1/downloads/android/apk',
    );
    await tester.pumpWidget(
      _wrapSection(
        HeroInstallActions(
          availabilityLoader: () async => AndroidDownloadAvailability(
            available: true,
            version: '2.6.1',
            downloadUri: target,
          ),
          launchDownload: (uri) async {
            launched.add(uri);
            return true;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('v2.6.1'), findsOneWidget);
    await tester.tap(find.byKey(const Key('hero-android-download')));
    await tester.pump();
    expect(launched, [target]);
  });

  testWidgets('hero install actions say when the release is unavailable', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapSection(
        HeroInstallActions(
          availabilityLoader: () async =>
              const AndroidDownloadAvailability.unavailable(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final button = tester.widget<AppButton>(
      find.byKey(const Key('hero-android-download')),
    );
    expect(button.onPressed, isNull);
    expect(
      find.text('The Android APK download link is unavailable. Try again later.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'AndroidInstallSection enables download button and launches gateway APK URL when available',
    (tester) async {
      final launched = <Uri>[];
      final target = Uri.parse(
        'https://api.asodya.com/apps/cortex/v1/downloads/android/apk',
      );
      await tester.pumpWidget(
        _wrapSection(
          AndroidInstallSection(
            key: const ValueKey('available-fixture'),
            availabilityLoader: () async => AndroidDownloadAvailability(
              available: true,
              version: '2.3.2+1',
              filename: 'cortex-2.3.2+1-release.apk',
              sizeBytes: 123456,
              downloadUri: target,
            ),
            launchDownload: (uri) async {
              launched.add(uri);
              return true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      final enabled = tester.widget<AppButton>(
        find.byKey(const Key('android-download')),
      );
      expect(enabled.onPressed, isNotNull);
      await tester.tap(find.byKey(const Key('android-download')));
      await tester.pump();
      expect(launched, [target]);
    },
  );

  testWidgets(
    'AndroidInstallSection resets stale availability when loader updates via didUpdateWidget',
    (tester) async {
      final target = Uri.parse(
        'https://api.asodya.com/apps/cortex/v1/downloads/android/apk',
      );
      Future<AndroidDownloadAvailability> initialLoader() async =>
          AndroidDownloadAvailability(
            available: true,
            version: '2.3.2+1',
            filename: 'cortex-2.3.2+1-release.apk',
            sizeBytes: 123456,
            downloadUri: target,
          );
      Future<AndroidDownloadAvailability> clearedLoader() async =>
          const AndroidDownloadAvailability.unavailable();
      Future<AndroidDownloadAvailability> nextReleaseLoader() async =>
          AndroidDownloadAvailability(
            available: true,
            version: '2.3.3+1',
            filename: 'cortex-2.3.3+1-release.apk',
            sizeBytes: 234567,
            downloadUri: target,
          );

      await tester.pumpWidget(
        _wrapSection(
          AndroidInstallSection(
            key: const ValueKey('stale-updated-fixture'),
            availabilityLoader: initialLoader,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('v2.3.2+1 · cortex-2.3.2+1-release.apk'),
        findsOneWidget,
      );

      await tester.pumpWidget(
        _wrapSection(
          AndroidInstallSection(
            key: const ValueKey('stale-updated-fixture'),
            availabilityLoader: clearedLoader,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final cleared = tester.widget<AppButton>(
        find.byKey(const Key('android-download')),
      );
      expect(cleared.onPressed, isNull);
      expect(find.text('v2.3.2+1 · cortex-2.3.2+1-release.apk'), findsNothing);

      await tester.pumpWidget(
        _wrapSection(
          AndroidInstallSection(
            key: const ValueKey('stale-updated-fixture'),
            availabilityLoader: nextReleaseLoader,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final updated = tester.widget<AppButton>(
        find.byKey(const Key('android-download')),
      );
      expect(updated.onPressed, isNotNull);
      expect(
        find.text('v2.3.3+1 · cortex-2.3.3+1-release.apk'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'Integrated Cortex39 buildRouter wires androidDownloadLoader onto /v1/home landing page',
    (tester) async {
      tester.view.physicalSize = const Size(1300, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final prefs = Preferences();
      addTearDown(prefs.dispose);
      final session = SessionController(
        service: SessionService(cookieReader: () => null),
      );
      await session.refresh();
      final target = Uri.parse(
        'https://api.asodya.com/apps/cortex/v1/downloads/android/apk',
      );
      final router = buildRouter(
        isNativeApp: false,
        session: session,
        auth: _TestAuth(),
        initialLocation: '/v1/home',
        androidDownloadLoader: () async => AndroidDownloadAvailability(
          available: true,
          version: '2.3.2+1',
          filename: 'cortex-2.3.2+1-release.apk',
          sizeBytes: 123456,
          sha256: 'a' * 64,
          downloadUri: target,
        ),
      );

      await tester.pumpWidget(
        PreferencesScope(
          preferences: prefs,
          child: MaterialApp.router(
            routerConfig: router,
            theme: cortexTheme(Brightness.dark),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('v2.3.2+1 · cortex-2.3.2+1-release.apk'),
        findsOneWidget,
      );
      final routedButton = tester.widget<AppButton>(
        find.byKey(const Key('android-download')),
      );
      expect(routedButton.onPressed, isNotNull);
    },
  );
}
