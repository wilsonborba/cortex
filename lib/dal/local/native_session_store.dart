import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';

/// Secrets used by the supported installed-app login and gateway session.
/// flutter_secure_storage delegates protection to each supported OS store.
class NativeSessionStore {
  const NativeSessionStore({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  final FlutterSecureStorage _storage;

  static const _sidKey = 'cortex.native.sid';
  static const _csrfKey = 'cortex.native.csrf';
  static const _pendingKey = 'cortex.native.pending_handoff';
  static const _lastRouteKey = 'cortex.native.last_route';
  static const _legalConsentKey = 'domain.legal::anon_record';
  static const _legalAckKey = 'domain.legal::anon_acknowledged';
  static const _platform = MethodChannel('com.asodya.cortex/native');

  // The standalone Mac channel uses the user's login Keychain, without a
  // team-provisioned sharing entitlement. Other platforms retain their defaults.
  static const _loginKeychain = MacOsOptions(
    usesDataProtectionKeychain: false,
    accessibility: null,
    synchronizable: false,
  );
  static const _legacyKeychain = MacOsOptions();
  bool get _isMac => !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

  bool _missingLegacyEntitlement(PlatformException error) =>
      error.details == -34018 ||
      error.code == '-34018' ||
      error.code == 'errSecMissingEntitlement';

  Future<void> _removeLegacy(String key) async {
    try {
      await _storage.delete(key: key, mOptions: _legacyKeychain);
    } on PlatformException catch (error) {
      if (!_missingLegacyEntitlement(error)) rethrow;
    }
  }

  Future<String?> _read(String key) async {
    if (!_isMac) return _storage.read(key: key);
    final current = await _storage.read(key: key, mOptions: _loginKeychain);
    // Empty is a durable logout/cancel tombstone, not a reason to resurrect
    // a credential from the older entitled Data Protection Keychain.
    if (current != null) return current.isEmpty ? null : current;
    String? legacy;
    try {
      legacy = await _storage.read(key: key, mOptions: _legacyKeychain);
    } on PlatformException catch (error) {
      if (!_missingLegacyEntitlement(error)) rethrow;
    }
    if (legacy == null || legacy.isEmpty) return null;
    await _write(key, legacy);
    return legacy;
  }

  Future<void> _write(String key, String value) async {
    if (!_isMac) return _storage.write(key: key, value: value);
    await _storage.write(key: key, value: value, mOptions: _loginKeychain);
    await _removeLegacy(key);
  }

  Future<void> _delete(String key) async {
    if (!_isMac) return _storage.delete(key: key);
    // Keep the tombstone even when the current signature cannot access the
    // previous store. A later entitled launch must not revive that session.
    await _storage.write(key: key, value: '', mOptions: _loginKeychain);
    await _removeLegacy(key);
  }

  Future<String> localizedCountryName(String countryCode) async {
    try {
      final name = await _platform.invokeMethod<String>(
        'localizedCountryName',
        {'countryCode': countryCode},
      );
      if (name != null && name.trim().isNotEmpty) return name;
    } on PlatformException {
      // Fall back to the ISO country code when localization is unavailable.
    } on MissingPluginException {
      // Non-Android targets keep the API-provided ISO code.
    }
    return countryCode;
  }

  Future<String?> readSessionId() async {
    final val = await _read(_sidKey);
    return (val != null && val.trim().isNotEmpty) ? val.trim() : null;
  }

  Future<String?> readCsrfToken() async {
    final val = await _read(_csrfKey);
    return (val != null && val.trim().isNotEmpty) ? val.trim() : null;
  }

  Future<void> writeSession({required String sid, required String csrf}) async {
    final cleanSid = sid.trim();
    final cleanCsrf = csrf.trim();
    if (cleanSid.isEmpty || cleanCsrf.isEmpty) {
      throw const FormatException(
        'Session ID and CSRF token must not be empty',
      );
    }
    try {
      await clearSession();
    } catch (e) {
      throw e is Exception ? e : Exception(e.toString());
    }
    try {
      await _write(_sidKey, cleanSid);
      await _write(_csrfKey, cleanCsrf);
    } catch (_) {
      await clearSession().catchError((_) {});
      rethrow;
    }
  }

  Future<void> clearSession() async {
    Object? firstError;
    try {
      await _delete(_sidKey);
    } catch (e) {
      firstError = e;
    }
    try {
      await _delete(_csrfKey);
    } catch (e) {
      firstError ??= e;
    }
    if (firstError != null) {
      throw firstError;
    }
  }

  Future<String?> readPendingHandoff() => _read(_pendingKey);
  Future<void> writePendingHandoff(String value) => _write(_pendingKey, value);
  Future<void> clearPendingHandoff() => _delete(_pendingKey);

  Future<String?> readLastNativeRoute() async {
    try {
      final val = await _read(_lastRouteKey);
      return (val != null && val.trim().isNotEmpty) ? val.trim() : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> writeLastNativeRoute(String route) async {
    try {
      await _write(_lastRouteKey, route.trim());
    } catch (_) {}
  }

  Future<void> clearLastNativeRoute() async {
    try {
      await _delete(_lastRouteKey);
    } catch (_) {}
  }

  Future<String?> readUiPreference(String key) async {
    try {
      return await _read('cortex.pref.$key');
    } catch (_) {
      return null;
    }
  }

  Future<void> writeUiPreference(String key, String value) async {
    try {
      await _write('cortex.pref.$key', value);
    } catch (_) {}
  }

  Future<bool> readLegalAcknowledged() async =>
      await _read(_legalAckKey) == 'true';
  Future<void> writeLegalAcknowledged(bool value) =>
      _write(_legalAckKey, value ? 'true' : 'false');
  Future<String?> readLegalConsentRecord() => _read(_legalConsentKey);
  Future<void> writeLegalConsentRecord(String value) =>
      _write(_legalConsentKey, value);
}
