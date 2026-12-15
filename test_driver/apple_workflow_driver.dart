import 'dart:async';
import 'dart:io';
import 'dart:convert';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final directory = Directory(
    Platform.environment['CORTEX_APPLE_ARTIFACTS'] ??
        '${Platform.environment['HOME']}/.cache/cortex-apple-artifacts',
  )..createSync(recursive: true);
  // The real browser launcher takes focus. Simulate the ordinary user's return
  // to this exact test app; never approve authentication or inspect browser data.
  Timer? returnTimer;
  if (Platform.environment['CORTEX_APPLE_HOSTED_BROWSER_RETURN'] == 'true') {
    returnTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      final uid = Platform.environment['CORTEX_APPLE_SIMULATOR_UDID'];
      if (uid != null) {
        await Process.run('xcrun', [
          'simctl',
          'launch',
          uid,
          'com.asodya.cortex',
        ]);
      } else if (Platform.isMacOS) {
        final app = Directory('build/macos/Build/Products/Debug/Cortex.app');
        if (app.existsSync()) {
          await Process.run('open', ['-a', app.absolute.path]);
        }
      }
    });
  }
  try {
    await integrationDriver(
      onScreenshot: (name, bytes, [args]) async {
        final safe = name.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
        await File('${directory.path}/$safe.png').writeAsBytes(bytes);
        return true;
      },
      responseDataCallback: (data) async {
        await File(
          '${directory.path}/native-workflow.json',
        ).writeAsString(const JsonEncoder.withIndent('  ').convert(data));
      },
    );
  } finally {
    returnTimer?.cancel();
  }
}
