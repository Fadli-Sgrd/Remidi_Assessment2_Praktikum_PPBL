import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Small persistence wrapper used for session settings and offline snapshots.
class LocalStorageService {
  final SharedPreferences prefs;
  const LocalStorageService(this.prefs);

  String? getString(String key) => prefs.getString(key);
  bool? getBool(String key) => prefs.getBool(key);
  Future<bool> setString(String key, String value) =>
      prefs.setString(key, value);
  Future<bool> setBool(String key, bool value) => prefs.setBool(key, value);
  Future<bool> remove(String key) => prefs.remove(key);

  List<dynamic>? getJsonList(String key) {
    final value = getString(key);
    return value == null ? null : jsonDecode(value) as List<dynamic>;
  }

  Future<bool> setJsonList(String key, List<Object?> value) =>
      setString(key, jsonEncode(value));
}
