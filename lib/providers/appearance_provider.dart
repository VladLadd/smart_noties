import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

enum GlassMode { automatic, frosted, simple }

/// Настройка устройства, общая для гостевого режима и аккаунта.
class AppearanceProvider extends ChangeNotifier {
  static const preferenceKey = 'glass_appearance_v1';
  static const themePreferenceKey = 'app_theme_mode_v1';
  final Future<SharedPreferences> Function() _preferences;
  GlassMode _mode = GlassMode.automatic;
  GlassMode get mode => _mode;
  ThemeMode _themeMode = ThemeMode.system;
  ThemeMode get themeMode => _themeMode;
  int _revision = 0;
  int _themeRevision = 0;
  bool _disposed = false;
  Future<void> _writes = Future.value();
  late final Future<void> ready;

  AppearanceProvider({Future<SharedPreferences> Function()? preferences})
      : _preferences = preferences ?? SharedPreferences.getInstance {
    ready = _load();
  }

  Future<void> _load() async {
    final revision = _revision;
    final themeRevision = _themeRevision;
    try {
      final prefs = await _preferences();
      final name = prefs.getString(preferenceKey);
      if (_disposed) return;
      if (revision == _revision) {
        _mode = GlassMode.values.firstWhere((mode) => mode.name == name,
            orElse: () => GlassMode.automatic);
      }
      if (themeRevision == _themeRevision) {
        final theme = prefs.getString(themePreferenceKey);
        _themeMode = ThemeMode.values.firstWhere((mode) => mode.name == theme,
            orElse: () => ThemeMode.system);
      }
      notifyListeners();
    } catch (_) {
      // Недоступное хранилище не мешает пользоваться приложением.
    }
  }

  Future<bool> setMode(GlassMode mode) {
    _revision++;
    _mode = mode;
    notifyListeners();
    return _persist(preferenceKey, mode.name);
  }

  Future<bool> setThemeMode(ThemeMode mode) {
    _themeRevision++;
    _themeMode = mode;
    notifyListeners();
    return _persist(themePreferenceKey, mode.name);
  }

  Future<bool> _persist(String key, String value) {
    final result = _writes.then((_) async {
      try {
        final prefs = await _preferences();
        return await prefs.setString(key, value);
      } catch (_) {
        return false;
      }
    });
    _writes = result.then((_) {});
    return result;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
