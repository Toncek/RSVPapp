import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _defaultWpmKey = 'default_wpm';

  // Default fallback is 300
  Future<int> getDefaultWpm() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_defaultWpmKey) ?? 300;
  }

  Future<void> setDefaultWpm(int wpm) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_defaultWpmKey, wpm);
  }
}
