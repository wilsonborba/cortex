import 'dart:async';
import 'dart:ui' show SemanticsAction;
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
  for (final locale in [
    const Locale('en'),
    const Locale('pt'),
    const Locale('th'),
  ]) {
    for (final brightness in Brightness.values) {
      for (final width in [390.0, 834.0, 1440.0]) {
        testWidgets(
          'one direct app action per platform $locale/$brightness/$width',
          (tester) async {
            tester.view.physicalSize = Size(width, 1000);
            tester.view.devicePixelRatio = 1;
            addTearDown(tester.view.reset);
            final opened = <Uri>[];
            await tester.pumpWidget(
              MaterialApp(
                theme: cortexTheme(brightness),
                locale: locale,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: Scaffold(
                  body: SingleChildScrollView(
                    child: AppleInstallSection(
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
            final context = tester.element(find.byType(AppleInstallSection));
            final l = AppLocalizations.of(context);
            final semantics = tester.ensureSemantics();
            expect(
              tester
                  .getSemantics(find.byKey(const Key('apple-download-macos')))
                  .label,
              l.appleDownloadMac,
            );
            expect(
              tester
                  .getSemantics(find.byKey(const Key('apple-download-ios')))
                  .label,
              l.appleDownloadIphone,
            );
            expect(
              tester
                  .getSemantics(find.byKey(const Key('apple-download-ipados')))
                  .label,
              l.appleDownloadIpad,
            );
            for (final id in ['macos', 'ios', 'ipados']) {
              expect(
                tester
                    .getSemantics(find.byKey(Key('apple-download-$id')))
                    .getSemanticsData()
                    .hasAction(SemanticsAction.tap),
                isTrue,
              );
            }
            expect(find.byType(AppButton), findsNWidgets(3));
            expect(find.text(l.appleDownloadMac), findsOneWidget);
            expect(find.text(l.appleDownloadIphone), findsOneWidget);
            expect(find.text(l.appleDownloadIpad), findsOneWidget);
            for (final rejected in [
              l.appleOfficialChannel,
              l.appleOfficialUnavailable,
              l.appleMacDevelopmentDownload,
              l.appleMacDevelopmentStatus,
              l.appleManualIpa,
              l.appleManualIosStatus,
              l.appleAppStore,
              l.appleTestflight,
            ]) {
              expect(find.text(rejected), findsNothing);
            }
            expect(opened, isEmpty);
            for (final id in ['macos', 'ios', 'ipados']) {
              final button = find.byKey(Key('apple-download-$id'));
              await tester.ensureVisible(button);
              await tester.tap(button);
              await tester.pumpAndSettle();
            }
            expect(opened.map((uri) => uri.toString()), [
              'https://api.asodya.com/apps/cortex/v1/downloads/macos/development.zip',
              'https://api.asodya.com/apps/cortex/v1/downloads/ios/manual.ipa',
              'https://api.asodya.com/apps/cortex/v1/downloads/ios/manual.ipa',
            ]);
            final macNode = tester.getSemantics(
              find.byKey(const Key('apple-download-macos')),
            );
            tester.binding.renderViews.first.owner!.semanticsOwner!
                .performAction(macNode.id, SemanticsAction.tap);
            await tester.pumpAndSettle();
            expect(opened.length, 4);
            expect(
              opened.last.toString(),
              'https://api.asodya.com/apps/cortex/v1/downloads/macos/development.zip',
            );
            expect(find.byKey(const Key('apple-option-macos')), findsOneWidget);
            expect(
              find.byKey(const Key('apple-option-macos-arm64')),
              findsNothing,
            );
            expect(
              find.byKey(const Key('apple-option-macos-x64')),
              findsNothing,
            );
            final guide = find.byKey(const Key('apple-guide-ios'));
            await tester.ensureVisible(guide);
            await tester.tap(guide);
            await tester.pumpAndSettle();
            expect(find.byType(AlertDialog), findsOneWidget);
            expect(find.text(l.appleManualGuideSteps), findsOneWidget);
            semantics.dispose();
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }
  testWidgets('direct download launch failure offers a retryable error', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: cortexTheme(Brightness.light),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: AppleInstallSection(launch: (_) async => false)),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('apple-download-macos')));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
  });
}
