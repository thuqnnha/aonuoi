import 'package:shared_preferences/shared_preferences.dart';

class ThemeRepository {
  static const _key = 'is_dark_mode';

  final SharedPreferences _prefs;

  ThemeRepository(this._prefs);

  bool get isDark => _prefs.getBool(_key) ?? false; // mặc định light

  Future<void> setDark(bool value) => _prefs.setBool(_key, value);

  static Future<ThemeRepository> create() async {
    final prefs = await SharedPreferences.getInstance();
    return ThemeRepository(prefs);
  }
}