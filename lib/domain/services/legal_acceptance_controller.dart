import 'package:flutter/foundation.dart';

import '../../dal/local/legal_consent_store.dart';
import '../../dal/remote/legal_api_adapter.dart';
import '../models/legal_acceptance.dart';

class LegalAcceptanceController extends ChangeNotifier {
  LegalAcceptanceController({
    required this.api,
    LegalConsentStore? consentStore,
  }) : _consentStore = consentStore;

  final LegalApiAdapter api;
  final LegalConsentStore? _consentStore;

  LegalAcceptanceStatus? status;
  bool loading = false;
  bool failed = false;
  bool acceptFailed = false;
  LegalDocumentType? accepting;
  int _generation = 0;
  int _acceptGeneration = 0;
  bool _disposed = false;

  Future<void> refresh() async {
    if (_disposed) return;
    final generation = ++_generation;
    loading = true;
    failed = false;
    acceptFailed = false;
    notifyListeners();
    try {
      var result = await api.status();
      if (_disposed || generation != _generation) return;
      result = await _syncPendingPreLoginConsent(result, generation);
      if (_disposed || generation != _generation) return;
      status = result;
    } catch (_) {
      if (_disposed || generation != _generation) return;
      failed = true;
    } finally {
      if (!_disposed && generation == _generation) {
        loading = false;
        notifyListeners();
      }
    }
  }

  /// Automatically syncs pre-login native legal acceptance after sign-in (`AS3.NATIVE.01`).
  Future<LegalAcceptanceStatus> _syncPendingPreLoginConsent(
    LegalAcceptanceStatus current,
    int generation,
  ) async {
    final store = _consentStore;
    if (store == null) return current;
    final record = await store.readRecord();
    if (record == null || record.synced || !record.allAccepted) {
      return current;
    }
    final pendingTypes = current.pending.map((doc) => doc.type).toList();
    if (pendingTypes.isEmpty) {
      await store.markSynced();
      return current;
    }
    var syncedAny = false;
    for (final type in pendingTypes) {
      final allowed =
          (type == LegalDocumentType.termsOfService && record.termsOfService) ||
          (type == LegalDocumentType.privacyPolicy && record.privacyPolicy);
      if (!allowed) continue;
      await api.accept(type);
      if (_disposed || generation != _generation) return current;
      syncedAny = true;
    }
    if (syncedAny) {
      final refreshed = await api.status();
      if (_disposed || generation != _generation) return refreshed;
      if (refreshed.pending.isEmpty) {
        await store.markSynced();
      }
      return refreshed;
    }
    return current;
  }

  Future<void> acceptDocument(LegalDocumentType type) async {
    if (_disposed || accepting != null) return;
    final actionGeneration = ++_acceptGeneration;
    accepting = type;
    acceptFailed = false;
    notifyListeners();
    try {
      await api.accept(type);
      if (_disposed || actionGeneration != _acceptGeneration) return;
      await refresh();
    } catch (_) {
      if (!_disposed && actionGeneration == _acceptGeneration) {
        acceptFailed = true;
      }
    } finally {
      if (!_disposed && actionGeneration == _acceptGeneration) {
        accepting = null;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _acceptGeneration++;
    super.dispose();
  }
}
