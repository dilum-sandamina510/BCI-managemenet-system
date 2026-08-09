import 'package:shared_preferences/shared_preferences.dart';

abstract class IKeyValueStorage {
  Future<List<String>?> getStringList(String key);
  Future<bool> setStringList(String key, List<String> value);
}

class SharedPrefsStorage implements IKeyValueStorage {
  @override
  Future<List<String>?> getStringList(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(key);
  }

  @override
  Future<bool> setStringList(String key, List<String> value) async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setStringList(key, value);
  }
}
