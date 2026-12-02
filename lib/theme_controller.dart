
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController {
  static final ValueNotifier<bool> isDarkMode =
      ValueNotifier<bool>(false);

  static Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    isDarkMode.value = prefs.getBool('dark_mode') ?? false;
  }

  static Future<void> setDarkMode(bool value) async {
    isDarkMode.value = value;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('dark_mode', value);
  }
}
