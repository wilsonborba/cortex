import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/settings.dart';
import '../../domain/models/desktop_release.dart';

class DesktopReleaseApi {
  const DesktopReleaseApi({this.client});
  final http.Client? client;

  Future<DesktopRelease?> fetch(DesktopPlatform platform) async {
    final connection = client ?? http.Client();
    try {
      return await _fetch(
        connection,
        platform,
      ).timeout(const Duration(seconds: 8));
    } finally {
      if (client == null) connection.close();
    }
  }

  Future<DesktopRelease?> _fetch(
    http.Client client,
    DesktopPlatform platform,
  ) async {
    final origin = Uri.parse(AppSettings.apiForAppsBaseUrl);
    final request = http.Request('GET', origin.resolve(platform.path))
      ..followRedirects = false
      ..headers['Accept'] = 'application/json';
    final response = await client.send(request);
    final body = <int>[];
    await for (final chunk in response.stream) {
      if (body.length + chunk.length > 65536) {
        throw const FormatException('Desktop catalog too large');
      }
      body.addAll(chunk);
    }
    if (response.statusCode == 404 || response.statusCode == 410) return null;
    if (response.statusCode != 200) {
      throw StateError('Desktop catalog unavailable');
    }
    final decoded = jsonDecode(utf8.decode(body));
    final data = decoded is Map ? decoded['data'] : null;
    if (data is! Map || data['available'] is! bool) {
      throw const FormatException('Invalid desktop catalog');
    }
    if (data['available'] == false) return null;
    final size = data['size_bytes'], sha = data['sha256'];
    final version = data['version'], build = data['build_number'];
    if (data['platform'] != platform.catalog ||
        data['distribution'] != platform.distribution ||
        data['download_path'] != platform.artifactPath ||
        version is! String ||
        (build != null && build is! int) ||
        size is! int ||
        size < 1 ||
        size > 64 * 1024 * 1024 ||
        sha is! String ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(sha)) {
      throw const FormatException('Unverified desktop release');
    }
    final parsed = DesktopVersion.parse(version, build: build as int?);
    if (parsed == null) throw const FormatException('Invalid desktop version');
    return DesktopRelease(
      parsed,
      origin.resolve(platform.artifactPath),
      sha,
      size,
    );
  }
}
