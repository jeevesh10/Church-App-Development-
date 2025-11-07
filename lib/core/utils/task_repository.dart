import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class TaskRepository {
  static const String _prefsKey = 'tasks_v1';

  Future<List<Map<String, dynamic>>> loadTasks() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
    return data.map<Map<String, dynamic>>((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> saveTasks(List<Map<String, dynamic>> tasks) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, jsonEncode(tasks));
  }
}



