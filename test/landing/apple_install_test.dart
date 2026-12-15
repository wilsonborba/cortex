import 'dart:async';
import 'dart:convert';
import 'package:cortex/dal/remote/apple_download_api.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/screens/landing/apple_install_section.dart';
import 'package:cortex/presentation/frontend/widgets/common/buttons.dart';
import 'package:cortex/presentation/frontend/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, Object?> mac({String? path}) => {
  'available': true,
  'platform': 'macos-arm64',
  'version': '2.9.0',
  'build_number': 22,
  'distribution': 'developer_id_notarized',
  'size_bytes': 100,
  'sha256': 'a' * 64,
  'download_path': path ?? '/apps/cortex/v1/downloads/macos-arm64/zip',
};
void main() {
  test(
    'Mac metadata accepts only canonical gateway ZIP and verified distribution',
    () async {
      for (final path in [
        '/apps/cortex/v1/downloads/macos-arm64/zip',
        'https://fsm.example/private',
        'https://github.com/unsigned.zip',
        '/apps/cortex/v1/downloads/macos-x64/zip',
      ]) {
        final api = HttpAppleDownloadApi(
          client: MockClient(
            (_) async =>
                http.Response(jsonEncode({'data': mac(path: path)}), 200),
          ),
        );
        final result = await api.fetch(ApplePlatform.macosArm64);
        expect(
          result.available,
          path == '/apps/cortex/v1/downloads/macos-arm64/zip',
        );
        if (result.available) {
          expect(
            result.uri.toString(),
            'https://api.asodya.com/apps/cortex/v1/downloads/macos-arm64/zip',
          );
        }
      }
      final invalid = mac()..['distribution'] = 'unsigned';
      expect(
        AppleAvailability.trustedUri(
          'https://api.asodya.com',
          ApplePlatform.macosArm64,
          invalid,
        ),
        isNull,
      );
    },
  );
  test('iOS permits only official channel-specific install links', () {
    for (final url in [
      'https://testflight.apple.com/join/1234ABCD',
      'https://evil.test/join/1234ABCD',
      'https://testflight.apple.com@evil.test/join/1234ABCD',
      'https://testflight.apple.com/join/1234ABCD?next=evil',
    ]) {
      expect(
        AppleAvailability.trustedUri(
              'https://api.asodya.com',
              ApplePlatform.ios,
              {'install_url': url, 'distribution': 'testflight'},
            ) !=
            null,
        url == 'https://testflight.apple.com/join/1234ABCD',
      );
    }
  });
  test(
    'missing releases, transient errors and oversized responses stay distinct',
    () async {
      for (final status in [404, 403, 503]) {
        final result = await HttpAppleDownloadApi(
          client: MockClient((_) async => http.Response('', status)),
        ).fetch(ApplePlatform.ios);
        expect(result.available, false);
        expect(result.error, status != 404);
      }
      final large = await HttpAppleDownloadApi(
        client: MockClient((_) async => http.Response('x' * 70000, 200)),
      ).fetch(ApplePlatform.ios);
      expect(large.available, false);
      expect(large.error, true);
    },
  );
  test(
    'slow metadata has one total deadline and cancels its body reader',
    () async {
      late Timer timer;
      final cancelled = Completer<void>();
      late StreamController<List<int>> body;
      body = StreamController<List<int>>(
        onListen: () {
          timer = Timer.periodic(const Duration(milliseconds: 5), (_) {
            body.add([32]);
          });
        },
        onCancel: () {
          timer.cancel();
          cancelled.complete();
        },
      );
      final api = HttpAppleDownloadApi(
        timeout: const Duration(milliseconds: 30),
        client: MockClient.streaming(
          (request, bytes) async => http.StreamedResponse(body.stream, 200),
        ),
      );
      final result = await api.fetch(ApplePlatform.ios);
      expect(result.available, false);
      expect(result.error, true);
      await cancelled.future.timeout(const Duration(seconds: 1));
    },
  );
  for (final scenario in [
    (390.0, const Locale('en')),
    (820.0, const Locale('pt')),
    (1440.0, const Locale('th')),
  ]) {
    testWidgets(
      'actual Apple section handles readiness without overflow ${scenario.$1}/${scenario.$2}',
      (tester) async {
        tester.view.physicalSize = Size(scenario.$1, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          MaterialApp(
            theme: cortexTheme(Brightness.light),
            locale: scenario.$2,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SingleChildScrollView(
                child: AppleInstallSection(
                  loader: (platform) async =>
                      AppleAvailability(platform: platform),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        for (final platform in ApplePlatform.values) {
          expect(
            tester
                .widget<AppButton>(
                  find.byKey(Key('apple-download-${platform.path}')),
                )
                .onPressed,
            isNull,
          );
        }
        expect(find.text('iPhone / iOS'), findsOneWidget);
        expect(find.text('iPad / iPadOS'), findsOneWidget);
        expect(
          tester
              .widget<AppButton>(find.byKey(const Key('apple-download-ipados')))
              .onPressed,
          isNull,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets('verified beta link opens only after explicit click', (
    tester,
  ) async {
    final opened = <Uri>[];
    await tester.pumpWidget(
      MaterialApp(
        theme: cortexTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: AppleInstallSection(
              loader: (platform) async => AppleAvailability(
                platform: platform,
                available: platform == ApplePlatform.ios,
                version: '2.9.0',
                distribution: 'testflight',
                uri: platform == ApplePlatform.ios
                    ? Uri.parse('https://testflight.apple.com/join/1234ABCD')
                    : null,
              ),
              launch: (uri) async {
                opened.add(uri);
                return true;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    final button = find.byKey(const Key('apple-download-ios'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(
      opened.single.toString(),
      'https://testflight.apple.com/join/1234ABCD',
    );
    final tablet = find.byKey(const Key('apple-download-ipados'));
    await tester.ensureVisible(tablet);
    await tester.tap(tablet);
    await tester.pumpAndSettle();
    expect(opened.length, 2);
    expect(opened[0], opened[1]);
  });
  testWidgets(
    'manual IPA and development ZIP use API independently of official availability',
    (tester) async {
      final opened = <Uri>[];
      await tester.pumpWidget(
        MaterialApp(
          theme: cortexTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: AppleInstallSection(
                loader: (platform) async =>
                    AppleAvailability(platform: platform),
                launch: (uri) async {
                  opened.add(uri);
                  return true;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final id in ['ios', 'ipados', 'macos-arm64', 'macos-x64']) {
        final button = find.byKey(Key('apple-manual-$id'));
        await tester.ensureVisible(button);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect(
          opened.last.toString(),
          id == 'ios' || id == 'ipados'
              ? 'https://api.asodya.com/apps/cortex/v1/downloads/ios/manual.ipa'
              : 'https://api.asodya.com/apps/cortex/v1/downloads/macos/development.zip',
        );
        expect(
          tester
              .widget<AppButton>(find.byKey(Key('apple-download-$id')))
              .onPressed,
          isNull,
        );
      }
      final guide = find.byKey(const Key('apple-guide-ios'));
      await tester.ensureVisible(guide);
      await tester.tap(guide);
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.textContaining('7 days'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.textContaining('Apple ID'),
        ),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
