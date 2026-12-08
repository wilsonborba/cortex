import 'package:flutter/foundation.dart';

import '../../dal/remote/legal_api_adapter.dart';
import '../models/legal_acceptance.dart';

class LegalAcceptanceController extends ChangeNotifier {
  LegalAcceptanceController({required this.api});
  final LegalApiAdapter api;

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
      final result = await api.status();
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
