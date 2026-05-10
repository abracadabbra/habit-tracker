import 'package:flutter/material.dart';

enum HabitFrequency {
  daily,    // 每天
  weekly,   // 每周
  monthly,  // 每月
}

class Habit {
  final String id;
  String name;
  String icon;       // emoji icon
  int colorValue;    // 颜色值
  HabitFrequency frequency;
  List<int> weekdays;  // 0=周日, 1=周一 ... 6=周六 (用于每周习惯)
  int targetCount;     // 每日目标次数
  String? note;
  DateTime createdAt;
  bool isActive;
  int sortOrder;

  Habit({
    required this.id,
    required this.name,
    this.icon = '✨',
    this.colorValue = 0xFF6C63FF,
    this.frequency = HabitFrequency.daily,
    this.weekdays = const [1, 2, 3, 4, 5, 6, 7],
    this.targetCount = 1,
    this.note,
    required this.createdAt,
    this.isActive = true,
    this.sortOrder = 0,
  });

  Color get color => Color(colorValue);

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'icon': icon,
      'colorValue': colorValue,
      'frequency': frequency.index,
      'weekdays': weekdays,
      'targetCount': targetCount,
      'note': note,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
      'sortOrder': sortOrder,
    };
  }

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'],
      name: map['name'],
      icon: map['icon'] ?? '✨',
      colorValue: map['colorValue'] ?? 0xFF6C63FF,
      frequency: HabitFrequency.values[map['frequency'] ?? 0],
      weekdays: List<int>.from(map['weekdays'] ?? [1, 2, 3, 4, 5, 6, 7]),
      targetCount: map['targetCount'] ?? 1,
      note: map['note'],
      createdAt: DateTime.parse(map['createdAt']),
      isActive: map['isActive'] ?? true,
      sortOrder: map['sortOrder'] ?? 0,
    );
  }
}
