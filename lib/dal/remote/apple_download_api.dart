import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/settings.dart';

enum ApplePlatform {
  macosArm64('macos-arm64'),
  macosX64('macos-x64'),
  ios('ios');

  const ApplePlatform(this.path);
  final String path;
}

class AppleAvailability {
  const AppleAvailability({
    required this.platform,
    this.available = false,
    this.error = false,
    this.version,
    this.uri,
    this.distribution,
  });
  final ApplePlatform platform;
  final bool available, error;
  final String? version, distribution;
  final Uri? uri;
  static Uri? trustedUri(String base, ApplePlatform platform, Map data) {
    if (platform == ApplePlatform.ios) {
      final url = Uri.tryParse(
        data['install_url'] is String ? data['install_url'] as String : '',
      );
      if (url == null ||
          url.scheme != 'https' ||
          url.userInfo.isNotEmpty ||
          url.hasPort ||
          url.hasQuery ||
          url.hasFragment) {
        return null;
      }
      final valid = switch (data['distribution']) {
        'app_store' =>
          url.host == 'apps.apple.com' &&
              url.pathSegments.any(
                (part) => RegExp(r'^id[0-9]+$').hasMatch(part),
              ),
        'testflight' =>
          url.host == 'testflight.apple.com' &&
              RegExp(r'^/join/[A-Za-z0-9]{8}$').hasMatch(url.path),
        _ => false,
      };
      return valid ? url : null;
    }
    if (data['distribution'] != 'developer_id_notarized' ||
        data['size_bytes'] is! int ||
        (data['size_bytes'] as int) <= 0 ||
        data['sha256'] is! String ||
        !RegExp(r'^[a-f0-9]{64}$').hasMatch(data['sha256'] as String)) {
      return null;
    }
    final gateway = Uri.tryParse(base);
    final path = '/apps/cortex/v1/downloads/${platform.path}/zip';
    if (gateway == null ||
        gateway.userInfo.isNotEmpty ||
        gateway.host.isEmpty ||
        !{'https', 'http'}.contains(gateway.scheme) ||
        data['download_path'] != path) {
      return null;
    }
    return Uri(
      scheme: gateway.scheme,
      host: gateway.host,
      port: gateway.hasPort ? gateway.port : null,
      path: path,
    );
  }
}

class HttpAppleDownloadApi {
  const HttpAppleDownloadApi({
    this.client,
    this.baseUrl = AppSettings.apiForAppsBaseUrl,
    this.timeout = const Duration(seconds: 8),
  });
  final http.Client? client;
  final String baseUrl;
  final Duration timeout;
  Future<AppleAvailability> fetch(ApplePlatform platform) async {
    final connection = client ?? http.Client();
    final clock = Stopwatch()..start();
    Duration remaining() {
      final left = timeout - clock.elapsed;
      if (left <= Duration.zero) {
        throw TimeoutException('Apple metadata deadline exceeded');
      }
      return left;
    }

    try {
      final base = Uri.parse(baseUrl);
      if (base.userInfo.isNotEmpty ||
          base.host.isEmpty ||
          !{'https', 'http'}.contains(base.scheme)) {
        return AppleAvailability(platform: platform, error: true);
      }
      final response = await connection
          .send(
            http.Request(
              'GET',
              Uri(
                scheme: base.scheme,
                host: base.host,
                port: base.hasPort ? base.port : null,
                path: '/apps/cortex/v1/downloads/${platform.path}',
              ),
            )..headers['Accept'] = 'application/json',
          )
          .timeout(remaining());
      if (response.statusCode != 200) {
        return AppleAvailability(
          platform: platform,
          error: response.statusCode != 404 && response.statusCode != 410,
        );
      }
      final bytes = <int>[];
      final chunks = StreamIterator(response.stream);
      try {
        while (await chunks.moveNext().timeout(remaining())) {
          final chunk = chunks.current;
          if (bytes.length + chunk.length > 64 * 1024) {
            return AppleAvailability(platform: platform, error: true);
          }
          bytes.addAll(chunk);
        }
      } finally {
        await chunks.cancel();
      }
      final decoded = jsonDecode(utf8.decode(bytes));
      final data = decoded is Map ? decoded['data'] : null;
      if (data is! Map || data['available'] is! bool) {
        return AppleAvailability(platform: platform, error: true);
      }
      if (data['available'] == false) {
        return AppleAvailability(platform: platform);
      }
      if (data['platform'] != platform.path ||
          data['version'] is! String ||
          data['build_number'] is! int ||
          (data['build_number'] as int) <= 0) {
        return AppleAvailability(platform: platform, error: true);
      }
      final uri = AppleAvailability.trustedUri(baseUrl, platform, data);
      return AppleAvailability(
        platform: platform,
        available: uri != null,
        error: uri == null,
        version: data['version'] as String,
        uri: uri,
        distribution: data['distribution'] as String?,
      );
    } catch (_) {
      return AppleAvailability(platform: platform, error: true);
    } finally {
      if (client == null) connection.close();
    }
  }
}
