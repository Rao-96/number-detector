import 'dart:convert';

import 'package:number_detectors/domain/models/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository {
  SettingsRepository(this._prefs);

  final SharedPreferences _prefs;
  static const _key = 'app_settings';

  AppSettings load() {
    final raw = _prefs.getString(_key);
    if (raw == null) {
      return const AppSettings();
    }
    return AppSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_key, jsonEncode(settings.toJson()));
  }
}
