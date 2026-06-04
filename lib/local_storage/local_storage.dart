import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  // LocalStorage._();

  // static final LocalStorage instance = LocalStorage._();

  Future<List<String>> loadEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> entries = prefs.getStringList('entries') ?? [];
    return entries;
  }

  Future<void> saveEntries(List<String> entries) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('entries', entries);
  }
}
