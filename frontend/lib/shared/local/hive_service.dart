import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  static const String _settingsBox = 'settings';
  static const String _cacheBox = 'cache';

  Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_settingsBox);
    await Hive.openBox(_cacheBox);
  }

  Box get settingsBox => Hive.box(_settingsBox);
  Box get cacheBox => Hive.box(_cacheBox);

  Future<void> saveSetting(String key, dynamic value) async {
    await settingsBox.put(key, value);
  }

  T? getSetting<T>(String key) => settingsBox.get(key) as T?;

  Future<void> cacheData(String key, dynamic value) async {
    await cacheBox.put(key, value);
  }

  T? getCachedData<T>(String key) => cacheBox.get(key) as T?;

  Future<void> clearCache() async {
    await cacheBox.clear();
  }
}
