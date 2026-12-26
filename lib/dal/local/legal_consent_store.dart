import 'dart:convert';

import 'native_session_store.dart';
import 'ui_preferences.dart';

/// Persisted pre-login legal consent state (`AS3.NATIVE.01`).
class LocalLegalConsentRecord {
  const LocalLegalConsentRecord({
    required this.termsOfService,
    required this.privacyPolicy,
    required this.synced,
  });

  final bool termsOfService;
  final bool privacyPolicy;
  final bool synced;

  bool get allAccepted => termsOfService && privacyPolicy;

  LocalLegalConsentRecord copyWith({
    bool? termsOfService,
    bool? privacyPolicy,
    bool? synced,
  }) => LocalLegalConsentRecord(
    termsOfService: termsOfService ?? this.termsOfService,
    privacyPolicy: privacyPolicy ?? this.privacyPolicy,
    synced: synced ?? this.synced,
  );

  Map<String, Object?> toJson() => {
    'terms_of_service': termsOfService,
    'privacy_policy': privacyPolicy,
    'synced': synced,
  };

  static LocalLegalConsentRecord? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return LocalLegalConsentRecord(
        termsOfService: decoded['terms_of_service'] == true,
        privacyPolicy: decoded['privacy_policy'] == true,
        synced: decoded['synced'] == true,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Local storage adapter for pre-login legal consent (`AS3.NATIVE.01`).
///
/// Uses canonical keys `domain.legal::anon_acknowledged` and
/// `domain.legal::anon_record` across web storage and native secure storage.
class LegalConsentStore {
  const LegalConsentStore({
    UiPreferenceStore preferences = const UiPreferenceStore(),
    NativeSessionStore? nativeStore,
  }) : _preferences = preferences,
       _nativeStore = nativeStore;

  static const String acknowledgedKey = 'domain.legal::anon_acknowledged';
  static const String recordKey = 'domain.legal::anon_record';

  final UiPreferenceStore _preferences;
  final NativeSessionStore? _nativeStore;

  Future<bool> isAcknowledged() async {
    if (_preferences.read(acknowledgedKey) == 'true') return true;
    try {
      final nativeAck = await _nativeStore?.readLegalAcknowledged();
      if (nativeAck == true) return true;
    } catch (_) {}
    final record = await readRecord();
    return record?.allAccepted == true;
  }

  Future<LocalLegalConsentRecord?> readRecord() async {
    final fromPrefs = LocalLegalConsentRecord.tryParse(
      _preferences.read(recordKey),
    );
    if (fromPrefs != null) return fromPrefs;
    try {
      return LocalLegalConsentRecord.tryParse(
        await _nativeStore?.readLegalConsentRecord(),
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> savePreLoginAcceptance() async {
    const record = LocalLegalConsentRecord(
      termsOfService: true,
      privacyPolicy: true,
      synced: false,
    );
    final encoded = jsonEncode(record.toJson());
    _preferences.write(acknowledgedKey, 'true');
    _preferences.write(recordKey, encoded);
    try {
      await _nativeStore?.writeLegalAcknowledged(true);
      await _nativeStore?.writeLegalConsentRecord(encoded);
    } catch (_) {}
  }

  Future<void> markSynced() async {
    final current = await readRecord();
    final updated = (current ??
            const LocalLegalConsentRecord(
              termsOfService: true,
              privacyPolicy: true,
              synced: true,
            ))
        .copyWith(synced: true);
    final encoded = jsonEncode(updated.toJson());
    _preferences.write(acknowledgedKey, 'true');
    _preferences.write(recordKey, encoded);
    try {
      await _nativeStore?.writeLegalAcknowledged(true);
      await _nativeStore?.writeLegalConsentRecord(encoded);
    } catch (_) {}
  }
}
