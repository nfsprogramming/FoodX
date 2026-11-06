import 'package:flutter/material.dart';

import '../repositories/settings_repository.dart';

class SettingsController extends ChangeNotifier {
  final SettingsRepository _repository;

  late ThemeMode _themeMode;
  late bool _notificationsEnabled;

  SettingsController(this._repository) {
    _loadSettings();
  }

  ThemeMode get themeMode => _themeMode;
  bool get notificationsEnabled => _notificationsEnabled;

  void _loadSettings() {
    _themeMode = _repository.getThemeMode();
    _notificationsEnabled = _repository.getNotificationsEnabled();
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _repository.saveThemeMode(mode);
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    notifyListeners();
    await _repository.saveNotificationsEnabled(enabled);
  }

  Future<void> resetSettings() async {
    await setThemeMode(ThemeMode.system);
    await setNotificationsEnabled(true);
  }
}
