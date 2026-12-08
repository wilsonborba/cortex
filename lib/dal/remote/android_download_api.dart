import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/settings.dart';

const androidAvailabilityGatewayPath = '/apps/cortex/v1/downloads/android';
const androidApkGatewayPath = '/apps/cortex/v1/downloads/android/apk';

class AndroidDownloadAvailability {
  const AndroidDownloadAvailability({
    required this.available,
    this.error = false,
    this.version,
    this.filename,
    this.sizeBytes,
    this.sha256,
    this.downloadUri,
  });

  const AndroidDownloadAvailability.unavailable({this.error = false})
    : available = false,
      version = null,
      filename = null,
      sizeBytes = null,
      sha256 = null,
      downloadUri = null;

  final bool available;
  final bool error;
  final String? version;
  final String? filename;
  final int? sizeBytes;
  final String? sha256;
  final Uri? downloadUri;
}

abstract interface class AndroidDownloadGateway {
  Future<AndroidDownloadAvailability> fetchAvailability();
}

/// Queries the public API for Apps Android availability route and resolves only
/// the canonical gateway download path (never direct FSM or GitHub URLs).
class HttpAndroidDownloadApi implements AndroidDownloadGateway {
  const HttpAndroidDownloadApi({http.Client? client, String? gatewayBaseUrl})
    : _client = client,
      _gatewayBaseUrl = gatewayBaseUrl ?? AppSettings.apiForAppsBaseUrl;

  /// Public fallback APK on GitHub Releases when the API download service fails.
  static final Uri githubFallbackApkUri = Uri.parse(
    'https://github.com/wilsonborba/cortex/releases/latest/download/cortex-android.apk',
  );

  final http.Client? _client;
  final String _gatewayBaseUrl;

  /// Resolves [rawPath] strictly against [gatewayBaseUrl] for the canonical
  /// `/apps/cortex/v1/downloads/android/apk` endpoint.
  static Uri? resolveDownloadUri(String gatewayBaseUrl, String? rawPath) {
    final base = Uri.tryParse(gatewayBaseUrl.trim());
    if (base == null ||
        !base.hasScheme ||
        (base.scheme != 'https' && base.scheme != 'http') ||
        base.host.isEmpty) {
      return null;
    }
    final candidate = (rawPath == null || rawPath.trim().isEmpty)
        ? androidApkGatewayPath
        : rawPath.trim();
    if (candidate != androidApkGatewayPath) {
      return null;
    }
    return base.replace(
      path: androidApkGatewayPath,
      query: null,
      fragment: null,
    );
  }

  @override
  Future<AndroidDownloadAvailability> fetchAvailability() async {
    final base = Uri.tryParse(_gatewayBaseUrl.trim());
    if (base == null || base.host.isEmpty) {
      return const AndroidDownloadAvailability.unavailable();
    }
    final uri = base.replace(
      path: androidAvailabilityGatewayPath,
      query: null,
      fragment: null,
    );
    try {
      final response =
          await (_client?.get(
                uri,
                headers: const {'Accept': 'application/json'},
              ) ??
              http.get(uri, headers: const {'Accept': 'application/json'}));
      if (response.statusCode != 200) {
        return AndroidDownloadAvailability.unavailable(
          error: response.statusCode >= 500 || response.statusCode == 408,
        );
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map) {
        return const AndroidDownloadAvailability.unavailable();
      }
      final data = decoded['data'];
      if (data is! Map || data['available'] != true) {
        return const AndroidDownloadAvailability.unavailable();
      }
      final downloadUri = resolveDownloadUri(
        _gatewayBaseUrl,
        data['download_path'] as String?,
      );
      if (downloadUri == null) {
        return const AndroidDownloadAvailability.unavailable();
      }
      final rawSize = data['size_bytes'];
      return AndroidDownloadAvailability(
        available: true,
        version: data['version'] is String ? data['version'] as String : null,
        filename: data['filename'] is String
            ? data['filename'] as String
            : null,
        sizeBytes: rawSize is int && rawSize > 0 ? rawSize : null,
        sha256: data['sha256'] is String ? data['sha256'] as String : null,
        downloadUri: downloadUri,
      );
    } on Object {
      return const AndroidDownloadAvailability.unavailable(error: true);
    }
  }
}
