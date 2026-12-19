import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dark / light mode. The choice is saved on the phone so it survives restarts.
class ThemeProvider extends ChangeNotifier {
  final _prefs = SharedPreferencesAsync();
  bool isDark = false;

  ThemeProvider() {
    _load();
  }

  Future<void> _load() async {
    try {
      isDark = await _prefs.getBool('isDark') ?? false;
      notifyListeners();
    } catch (_) {}
  }

  Future<void> toggle() async {
    isDark = !isDark;
    notifyListeners();
    try {
      await _prefs.setBool('isDark', isDark);
    } catch (_) {}
  }
}
