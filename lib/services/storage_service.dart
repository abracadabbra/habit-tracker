import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit.dart';
import '../models/habit_record.dart';

class StorageService {
  static const String _habitsKey = 'habits';
  static const String _recordsKey = 'habit_records';
  static const String _settingsKey = 'settings';

  // ===== 习惯 CRUD =====
  
  Future<List<Habit>> loadHabits() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_habitsKey);
    if (data == null) return [];
    
    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((item) => Habit.fromMap(item)).toList();
  }

  Future<void> saveHabits(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    final data = json.encode(habits.map((h) => h.toMap()).toList());
    await prefs.setString(_habitsKey, data);
  }

  // ===== 打卡记录 CRUD =====
  
  Future<List<HabitRecord>> loadRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_recordsKey);
    if (data == null) return [];
    
    final List<dynamic> jsonList = json.decode(data);
    return jsonList.map((item) => HabitRecord.fromMap(item)).toList();
  }

  Future<void> saveRecords(List<HabitRecord> records) async {
    final prefs = await SharedPreferences.getInstance();
    final data = json.encode(records.map((r) => r.toMap()).toList());
    await prefs.setString(_recordsKey, data);
  }

  // ===== 设置 =====
  
  Future<Map<String, dynamic>> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_settingsKey);
    if (data == null) return {};
    return json.decode(data);
  }

  Future<void> saveSettings(Map<String, dynamic> settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_settingsKey, json.encode(settings));
  }

  // ===== 清除所有数据 =====
  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
}
