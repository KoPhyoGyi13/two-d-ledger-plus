import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'l10n.dart';

class AppSettings extends ChangeNotifier {
  AppLang language = AppLang.my;
  ThemeMode themeMode = ThemeMode.light;

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    language = p.getString('lang') == 'en' ? AppLang.en : AppLang.my;
    themeMode = switch (p.getString('theme')) {
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
    L10n.lang = language;
    notifyListeners();
  }

  Future<void> setLanguage(AppLang v) async {
    language = v;
    L10n.lang = v;
    final p = await SharedPreferences.getInstance();
    await p.setString('lang', v.name);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode v) async {
    themeMode = v;
    final p = await SharedPreferences.getInstance();
    await p.setString('theme', v.name);
    notifyListeners();
  }
}
