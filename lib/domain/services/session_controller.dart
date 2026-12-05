import 'package:flutter/foundation.dart';
import '../models/session_status.dart';
import 'session_service.dart';

/// Live sign-in state for the router (28.2). It reads the real cookie each time.
class SessionController extends ChangeNotifier {
  SessionController({this.service = const SessionService()});
  final SessionService service;
  bool _signedIn = false;
  int _revision = 0;
  bool get signedIn => _signedIn;
  int get revision => _revision;

  Future<void> refresh() async {
    final revision = ++_revision;
    try {
      final value = (await service.currentStatus()).canEnterChat;
      if (revision != _revision) return;
      if (value != _signedIn) {
        _signedIn = value;
        notifyListeners();
      }
    } catch (_) {
      if (revision == _revision && _signedIn) {
        _signedIn = false;
        notifyListeners();
      }
    }
  }

  /// Drops local session state only after the gateway's read-only session
  /// check has confirmed that the session is missing or expired.
  Future<void> rejectGatewaySession({required int expectedRevision}) async {
    if (!_signedIn || expectedRevision != _revision) return;
    _revision++;
    _signedIn = false;
    notifyListeners();
    try {
      await service.clear();
    } catch (_) {
      // The router must still leave protected screens if local cleanup fails.
    }
  }
}
