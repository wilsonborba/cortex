import 'dart:io';
import 'dart:convert';
import 'package:integration_test/integration_test_driver_extended.dart';

Future<void> main() async {
  final directory = Directory(
    Platform.environment['CORTEX_APPLE_ARTIFACTS'] ??
        '${Platform.environment['HOME']}/.cache/cortex-apple-artifacts',
  )..createSync(recursive: true);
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
}
