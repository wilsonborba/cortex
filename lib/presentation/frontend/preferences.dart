import 'dart:async';

import '../../dal/local/native_session_store.dart';
import '../../dal/local/ui_preferences.dart';
import 'package:flutter/material.dart';

/// Language and theme switches of the header (24.A.7).
class Preferences extends ChangeNotifier {
  Preferences({UiPreferenceStore? store, NativeSessionStore? nativeStore})
    : _store = store ?? const UiPreferenceStore(),
      _nativeStore = nativeStore {
    _applyValues(
      theme: _read('cortex.ui.theme'),
      locale: _read('cortex.ui.locale'),
      collapsed: _read('cortex.ui.sidebarCollapsed'),
      inspectionSeen: _read('cortex.ui.inspectionSeen'),
    );
  }
  final UiPreferenceStore _store;
  final NativeSessionStore? _nativeStore;

  void _applyValues({
    String? theme,
    String? locale,
    String? collapsed,
    String? inspectionSeen,
  }) {
    if (theme != null) {
      _theme = switch (theme) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };
    }
    if (locale != null) {
      _locale = switch (locale) {
        'en' => const Locale('en'),
        'pt_BR' => const Locale('pt', 'BR'),
        'th' => const Locale('th'),
        _ => null,
      };
    }
    if (collapsed != null) _collapsed = collapsed == 'true';
    if (inspectionSeen != null) _inspectionSeen = inspectionSeen == 'true';
  }

  Future<void> loadNative() async {
    final store = _nativeStore;
    if (store == null) return;
    final theme = await store.readUiPreference('cortex.ui.theme');
    final locale = await store.readUiPreference('cortex.ui.locale');
    final collapsed = await store.readUiPreference('cortex.ui.sidebarCollapsed');
    final seen = await store.readUiPreference('cortex.ui.inspectionSeen');
    _applyValues(
      theme: theme,
      locale: locale,
      collapsed: collapsed,
      inspectionSeen: seen,
    );
    notifyListeners();
  }

  String? _read(String key) {
    try {
      return _store.read(key);
    } catch (_) {
      return null;
    }
  }

  void _save(String key, String value) {
    try {
      _store.write(key, value);
    } catch (_) {}
    final store = _nativeStore;
    if (store != null) {
      unawaited(store.writeUiPreference(key, value));
    }
  }

  bool _collapsed = false;
  bool get collapsed => _collapsed;
  set collapsed(bool value) {
    if (_collapsed == value) return;
    _collapsed = value;
    _save('cortex.ui.sidebarCollapsed', '$value');
    notifyListeners();
  }

  /// The answer inspect action played its one discovery pulse (cortex#77).
  bool _inspectionSeen = false;
  bool get inspectionSeen => _inspectionSeen;
  set inspectionSeen(bool value) {
    if (_inspectionSeen == value) return;
    _inspectionSeen = value;
    _save('cortex.ui.inspectionSeen', '$value');
  }

  Locale? _locale;
  ThemeMode _theme = ThemeMode.system;
  Locale? get locale => _locale;
  ThemeMode get theme => _theme;
  set locale(Locale? value) {
    _locale = value?.languageCode == 'pt' ? const Locale('pt', 'BR') : value;
    _save(
      'cortex.ui.locale',
      value == null
          ? 'system'
          : value.languageCode == 'pt'
          ? 'pt_BR'
          : value.languageCode,
    );
    notifyListeners();
  }

  set theme(ThemeMode value) {
    _theme = value;
    _save('cortex.ui.theme', value.name);
    notifyListeners();
  }
}

class PreferencesScope extends InheritedNotifier<Preferences> {
  const PreferencesScope({
    super.key,
    required Preferences preferences,
    required super.child,
  }) : super(notifier: preferences);
  static Preferences of(BuildContext context) => maybeOf(context)!;
  static Preferences? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PreferencesScope>()?.notifier;
}
