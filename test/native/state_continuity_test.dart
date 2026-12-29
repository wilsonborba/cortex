import 'package:cortex/dal/local/native_session_store.dart';
import 'package:cortex/presentation/frontend/preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

class _MemoryVaultStorage extends FlutterSecureStorage {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => values[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    values.remove(key);
  }
}

void main() {
  group('AS3.NATIVE.STATE.01 Cortex native route and preference continuity', () {
    test('persists and restores last native route across cold restart', () async {
      final vault = _MemoryVaultStorage();
      final store1 = NativeSessionStore(storage: vault);
      await store1.writeLastNativeRoute('/v1/remote');

      final store2 = NativeSessionStore(storage: vault);
      expect(await store2.readLastNativeRoute(), '/v1/remote');

      await store2.clearLastNativeRoute();
      expect(await store2.readLastNativeRoute(), isNull);
    });

    test('persists and restores theme, locale, and sidebar state natively', () async {
      final vault = _MemoryVaultStorage();
      final store1 = NativeSessionStore(storage: vault);
      final prefs1 = Preferences(nativeStore: store1);
      prefs1.theme = ThemeMode.dark;
      prefs1.locale = const Locale('pt', 'BR');
      prefs1.collapsed = true;
      await Future<void>.delayed(Duration.zero);

      final store2 = NativeSessionStore(storage: vault);
      final prefs2 = Preferences(nativeStore: store2);
      await prefs2.loadNative();
      expect(prefs2.theme, ThemeMode.dark);
      expect(prefs2.locale, const Locale('pt', 'BR'));
      expect(prefs2.collapsed, isTrue);
    });
  });
}
