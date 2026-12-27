import 'dart:ffi';
import 'dart:io';

import 'package:asodya_ui/asodya_ui.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import '../../core/settings.dart';
import '../../domain/models/desktop_release.dart';

DesktopPlatform? get desktopPlatform {
  if (Platform.isLinux && Abi.current() == Abi.linuxX64) {
    return DesktopPlatform.linux;
  }
  if (Platform.isMacOS) return DesktopPlatform.macos;
  return null;
}

String? get _managedRoot {
  final home = Platform.environment['HOME'];
  if (home == null || home.isEmpty) return null;
  final xdg = Platform.environment['XDG_DATA_HOME'];
  final base = xdg != null && xdg.startsWith('/') ? xdg : '$home/.local/share';
  return '$base/cortex-desktop/current';
}

Future<bool> isManagedDesktopInstallation() async {
  if (desktopPlatform == DesktopPlatform.macos) return true;
  final root = _managedRoot;
  if (desktopPlatform != DesktopPlatform.linux || root == null) return false;
  try {
    return Platform.resolvedExecutable ==
            await File('$root/bundle/cortex').resolveSymbolicLinks() &&
        await File('$root/.cortex-installed').readAsString() ==
            'cortex-desktop-v1\n' &&
        await File('$root/bundle/install-cortex-desktop').exists();
  } on FileSystemException {
    return false;
  }
}

Future<DesktopVersion?> currentDesktopVersion() async {
  if (await isManagedDesktopInstallation()) {
    final root = _managedRoot!;
    final version = (await File('$root/VERSION').readAsString()).trim();
    final build = int.tryParse(
      (await File('$root/BUILD_NUMBER').readAsString()).trim(),
    );
    return DesktopVersion.parse(version, build: build);
  }
  if (desktopPlatform == DesktopPlatform.macos) {
    final contents = File(Platform.resolvedExecutable).parent.parent.path;
    final version = await Process.run('/usr/bin/plutil', [
      '-extract',
      'CFBundleShortVersionString',
      'raw',
      '$contents/Info.plist',
    ]);
    if (version.exitCode == 0) {
      final build = await Process.run('/usr/bin/plutil', [
        '-extract',
        'CFBundleVersion',
        'raw',
        '$contents/Info.plist',
      ]);
      final parsed = DesktopVersion.parse(
        (version.stdout as String).trim(),
        build: build.exitCode == 0
            ? int.tryParse((build.stdout as String).trim())
            : null,
      );
      if (parsed != null) return parsed;
    }
  }
  final display = RegExp(
    r'^v([0-9]+\.[0-9]+\.[0-9]+)(?: · |$)',
  ).firstMatch(AppSettings.buildVersion);
  return display == null ? null : DesktopVersion.parse(display[1]!);
}

Future<void> updateManagedDesktop(DesktopRelease release) async {
  if (desktopPlatform == DesktopPlatform.macos) {
    const config = AsodyaDesktopUpdateConfig(
      appSlug: 'cortex',
      linuxExecutableName: 'cortex',
      macosBundleId: 'com.asodya.cortex',
      macosAppBundleName: 'Cortex.app',
    );
    final filename = release.uri.pathSegments.isNotEmpty
        ? release.uri.pathSegments.last
        : 'cortex-macos.zip';
    await AsodyaDesktopUpdater().installAndRestart(
      config: config,
      release: AsodyaDesktopRelease(
        platform: AsodyaDesktopPlatform.macos,
        version: release.version.version,
        buildNumber: release.version.build?.toString(),
        filename: filename,
        downloadUrl: release.uri,
        sha256: release.sha256,
        sizeBytes: release.size,
      ),
    );
    return;
  }
  if (!await isManagedDesktopInstallation()) {
    throw StateError('Cortex is not a managed desktop installation');
  }
  final root = _managedRoot!;
  final temporary = await Directory.systemTemp.createTemp(
    'cortex-desktop-update-',
  );
  final client = http.Client();
  try {
    final archive = File('${temporary.path}/cortex.tar.gz');
    final request = http.Request('GET', release.uri)..followRedirects = false;
    final response = await client
        .send(request)
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw StateError('Desktop download failed');
    final sink = archive.openWrite();
    var received = 0;
    try {
      final deadline = Stopwatch()..start();
      await for (final bytes in response.stream.timeout(
        const Duration(seconds: 20),
      )) {
        received += bytes.length;
        if (received > release.size ||
            deadline.elapsed > const Duration(minutes: 8)) {
          throw StateError('Desktop download limit exceeded');
        }
        sink.add(bytes);
        await sink.flush();
      }
    } finally {
      await sink.close();
    }
    if (received != release.size ||
        (await sha256.bind(archive.openRead()).first).toString() !=
            release.sha256) {
      throw StateError('Desktop download checksum mismatch');
    }
    final result = await Process.run('/bin/bash', [
      '$root/bundle/install-cortex-desktop',
      '--archive',
      archive.path,
      release.sha256,
      release.version.version,
      if (release.version.build != null) release.version.build.toString(),
    ]);
    if (result.exitCode != 0) throw StateError('Desktop installation failed');
    await Process.start(
      '$root/bundle/cortex',
      const [],
      mode: ProcessStartMode.detached,
    );
  } finally {
    client.close();
    await temporary.delete(recursive: true);
  }
  exit(0);
}
