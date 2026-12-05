import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/settings.dart';
import '../../core/utils/csrf.dart';
import '../../domain/models/api.dart';
import '../../domain/models/legal_acceptance.dart';
import 'credentials_client.dart';

class LegalApiAdapter {
  LegalApiAdapter({String? baseUrl, http.Client? client, this.onMissingSession})
    : _baseUrl = baseUrl ?? AppSettings.apiForAppsBaseUrl,
      _client = client ?? createCredentialsClient();

  final String _baseUrl;
  final http.Client _client;
  final Future<void> Function()? onMissingSession;

  Uri _uri(String path) => Uri.parse('$_baseUrl/apps/domain/v1/legal/$path');

  Map<String, String> get _headers {
    final csrf = readCsrfToken();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (csrf != null && csrf.isNotEmpty) 'X-CSRF-Token': csrf,
      if (csrf != null && csrf.isNotEmpty) 'X-CSRFToken': csrf,
    };
  }

  Future<LegalAcceptanceStatus> status() async {
    try {
      final response = await _client.get(_uri('status'), headers: _headers);
      final body = _decode(response);
      final data = body['data'];
      return LegalAcceptanceStatus.fromJson(data);
    } on ApiError catch (error) {
      await _recheckIfSessionRejected(error);
      rethrow;
    }
  }

  Future<void> accept(LegalDocumentType type) async {
    try {
      final response = await _client.post(
        _uri('accept'),
        headers: _headers,
        body: jsonEncode({'document_type': type.wireName}),
      );
      _decode(response);
    } on ApiError catch (error) {
      await _recheckIfSessionRejected(error);
      rethrow;
    }
  }

  Future<void> _recheckIfSessionRejected(ApiError error) async {
    if (error.status == 403 &&
        error.message.trim() == 'Missing Authentications Parameters...') {
      await onMissingSession?.call();
    }
  }

  Map<String, dynamic> _decode(http.Response response) {
    Map<String, dynamic> body = const {};
    try {
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is Map) body = decoded.cast<String, dynamic>();
    } catch (_) {}
    if (response.statusCode < 200 || response.statusCode >= 300) {
      final detail = body['detail'] ?? body['message'] ?? response.reasonPhrase;
      throw ApiError(response.statusCode, null, '$detail');
    }
    return body;
  }
}
