import 'dart:convert';

import 'package:cortex/dal/remote/desktop_release_api.dart';
import 'package:cortex/domain/models/desktop_release.dart';
import 'package:cortex/l10n/generated/app_localizations.dart';
import 'package:cortex/presentation/frontend/handlers/desktop_update.dart';
import 'package:cortex/presentation/frontend/widgets/common/desktop_update_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:url_launcher/url_launcher.dart';

Map<String, Object?> release(DesktopPlatform platform) => {
  'available': true,
  'platform': platform.catalog,
  'version': '2.10.1',
  'build_number': 31,
  'size_bytes': 1024,
  'sha256': 'a' * 64,
  'distribution': platform.distribution,
  'download_path': platform.artifactPath,
};

DesktopReleaseApi api(DesktopPlatform platform, Map<String, Object?> data) =>
    DesktopReleaseApi(
      client: MockClient((request) async {
        expect(request.url.host, 'api.asodya.com');
        expect(request.url.path, platform.path);
        expect(request.followRedirects, isFalse);
        return http.Response(jsonEncode({'data': data}), 200);
      }),
    );

void main() {
  test('stable version comparison supports optional build numbers', () {
    final running = DesktopVersion.parse('2.10.0', build: 30)!;
    expect(DesktopVersion.parse('2.9.9')!.compareTo(running), isNegative);
    expect(
      DesktopVersion.parse('2.10.0', build: 31)!.compareTo(running),
      isPositive,
    );
    expect(DesktopVersion.parse('2.10.0')!.compareTo(running), 0);
    expect(DesktopVersion.parse('2.10.0-rc.1'), isNull);
  });

  test('rejects CLI, remote paths and unverified catalog records', () async {
    final platform = DesktopPlatform.linux;
    for (final override in [
      {'download_path': '/apps/cortex/v1/downloads/cli/linux-x64/tar.gz'},
      {'download_path': 'https://elsewhere.invalid/linux.tar.gz'},
      {'sha256': ''},
      {'platform': 'macos'},
      {'size_bytes': 0},
    ]) {
      await expectLater(
        api(platform, {...release(platform), ...override}).fetch(platform),
        throwsFormatException,
      );
    }
    expect(await api(platform, {'available': false}).fetch(platform), isNull);
  });

  test(
    'macOS accepts the explicit development archive with no build metadata',
    () async {
      final platform = DesktopPlatform.macos;
      final data = release(platform)..remove('build_number');
      final result = await api(platform, data).fetch(platform);
      expect(result!.version.build, isNull);
      expect(result.uri.path, platform.artifactPath);
    },
  );

  for (final platform in DesktopPlatform.values) {
    testWidgets('the desktop action checks and explicitly applies $platform', (
      tester,
    ) async {
      DesktopRelease? installed;
      Uri? opened;
      final service = DesktopUpdateService(
        api: api(platform, release(platform)),
        currentVersion: () async => DesktopVersion.parse('2.10.0'),
        managedInstallation: () async => platform == DesktopPlatform.linux,
        install: (candidate) async {
          installed = candidate;
        },
        open: (uri, {mode = LaunchMode.platformDefault}) async {
          expect(mode, LaunchMode.externalApplication);
          opened = uri;
          return true;
        },
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showDesktopUpdateDialog(
                  context,
                  platform,
                  service: service,
                ),
                child: const Text('Check'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Check'));
      await tester.pumpAndSettle();
      expect(find.text('Cortex 2.10.1 is available.'), findsOneWidget);
      expect(installed, isNull);
      expect(opened, isNull);
      final isLinux = platform == DesktopPlatform.linux;
      await tester.tap(
        find.text(isLinux ? 'Install and restart' : 'Download update'),
      );
      await tester.pumpAndSettle();
      expect(
        isLinux ? installed?.uri.path : opened?.path,
        platform.artifactPath,
      );
    });
  }
}
