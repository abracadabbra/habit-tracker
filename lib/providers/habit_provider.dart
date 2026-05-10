import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/habit.dart';
import '../models/habit_record.dart';
import '../services/storage_service.dart';
import '../utils/helpers.dart';

class HabitProvider extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final Uuid _uuid = const Uuid();

  List<Habit> _habits = [];
  List<HabitRecord> _records = [];
  DateTime _selectedDate = DateHelper.today();

  // Getters
  List<Habit> get habits => _habits;
  List<HabitRecord> get records => _records;
  DateTime get selectedDate => _selectedDate;

  // 获取活跃的习惯
  List<Habit> get activeHabits =>
      _habits.where((h) => h.isActive).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  // 获取今日的习惯（根据频率和星期几过滤）
  List<Habit> get todayHabits {
    final today = _selectedDate;
    final weekday = today.weekday; // 1=周一 ... 7=周日
    
    return activeHabits.where((habit) {
      switch (habit.frequency) {
        case HabitFrequency.daily:
          return true;
        case HabitFrequency.weekly:
          return habit.weekdays.contains(weekday);
        case HabitFrequency.monthly:
          return today.day == 1; // 每月1号
      }
    }).toList();
  }

  HabitProvider() {
    _loadData();
  }

  Future<void> _loadData() async {
    _habits = await _storage.loadHabits();
    _records = await _storage.loadRecords();
    notifyListeners();
  }

  // 设置选中日期
  void setSelectedDate(DateTime date) {
    _selectedDate = date;
    notifyListeners();
  }

  // ===== 习惯管理 =====

  // 添加习惯
  Future<void> addHabit({
    required String name,
    String icon = '✨',
    int colorValue = 0xFF6C63FF,
    HabitFrequency frequency = HabitFrequency.daily,
    List<int> weekdays = const [1, 2, 3, 4, 5, 6, 7],
    int targetCount = 1,
    String? note,
  }) async {
    final habit = Habit(
      id: _uuid.v4(),
      name: name,
      icon: icon,
      colorValue: colorValue,
      frequency: frequency,
      weekdays: weekdays,
      targetCount: targetCount,
      note: note,
      createdAt: DateTime.now(),
      sortOrder: _habits.length,
    );
    
    _habits.add(habit);
    await _storage.saveHabits(_habits);
    notifyListeners();
  }

  // 更新习惯
  Future<void> updateHabit(Habit habit) async {
    final index = _habits.indexWhere((h) => h.id == habit.id);
    if (index != -1) {
      _habits[index] = habit;
      await _storage.saveHabits(_habits);
      notifyListeners();
    }
  }

  // 删除习惯
  Future<void> deleteHabit(String habitId) async {
    _habits.removeWhere((h) => h.id == habitId);
    _records.removeWhere((r) => r.habitId == habitId);
    await _storage.saveHabits(_habits);
    await _storage.saveRecords(_records);
    notifyListeners();
  }

  // 切换习惯启用状态
  Future<void> toggleHabitActive(String habitId) async {
    final index = _habits.indexWhere((h) => h.id == habitId);
    if (index != -1) {
      _habits[index].isActive = !_habits[index].isActive;
      await _storage.saveHabits(_habits);
      notifyListeners();
    }
  }

  // ===== 打卡操作 =====

  // 打卡（完成一次）
  Future<void> checkIn(String habitId, {DateTime? date, String? note}) async {
    final checkDate = date ?? _selectedDate;
    final dateOnly = DateTime(checkDate.year, checkDate.month, checkDate.day);
    
    // 查找今天的记录
    final existingRecord = _getRecord(habitId, dateOnly);
    
    if (existingRecord != null) {
      // 已有记录，增加次数
      final habit = _habits.firstWhere((h) => h.id == habitId);
      if (existingRecord.count < habit.targetCount) {
        existingRecord.count++;
        existingRecord.completedAt = DateTime.now();
      }
    } else {
      // 新建记录
      final record = HabitRecord(
        id: _uuid.v4(),
        habitId: habitId,
        date: dateOnly,
        count: 1,
        note: note,
        completedAt: DateTime.now(),
      );
      _records.add(record);
    }
    
    await _storage.saveRecords(_records);
    notifyListeners();
  }

  // 取消打卡
  Future<void> checkOut(String habitId, {DateTime? date}) async {
    final checkDate = date ?? _selectedDate;
    final dateOnly = DateTime(checkDate.year, checkDate.month, checkDate.day);
    
    final existingRecord = _getRecord(habitId, dateOnly);
    
    if (existingRecord != null) {
      if (existingRecord.count > 1) {
        existingRecord.count--;
      } else {
        _records.remove(existingRecord);
      }
      await _storage.saveRecords(_records);
      notifyListeners();
    }
  }

  // 获取指定日期指定习惯的记录
  HabitRecord? _getRecord(String habitId, DateTime date) {
    try {
      return _records.firstWhere(
        (r) => r.habitId == habitId && _isSameDay(r.date, date),
      );
    } catch (_) {
      return null;
    }
  }

  // 检查某天某习惯是否完成
  bool isCompleted(String habitId, DateTime date) {
    final record = _getRecord(habitId, date);
    if (record == null) return false;
    final habit = _habits.firstWhere((h) => h.id == habitId);
    return record.count >= habit.targetCount;
  }

  // 获取某天某习惯的完成次数
  int getCompletionCount(String habitId, DateTime date) {
    final record = _getRecord(habitId, date);
    return record?.count ?? 0;
  }

  // 获取某习惯的连续天数
  int getStreak(String habitId) {
    final habitRecords = _records
        .where((r) => r.habitId == habitId)
        .map((r) => r.date)
        .toList();
    return DateHelper.calculateStreak(habitRecords);
  }

  // 获取某习惯的总打卡次数
  int getTotalCheckIns(String habitId) {
    return _records
        .where((r) => r.habitId == habitId)
        .fold(0, (sum, r) => sum + r.count);
  }

  // 获取某习惯的完成率（最近30天）
  double getCompletionRate(String habitId, {int days = 30}) {
    final today = DateHelper.today();
    final startDate = today.subtract(Duration(days: days - 1));
    
    int completedDays = 0;
    for (int i = 0; i < days; i++) {
      final date = startDate.add(Duration(days: i));
      if (isCompleted(habitId, date)) {
        completedDays++;
      }
    }
    
    return days > 0 ? completedDays / days : 0;
  }

  // 获取某天的所有完成记录
  Map<String, bool> getDayCompletionStatus(DateTime date) {
    final status = <String, bool>{};
    for (final habit in todayHabits) {
      status[habit.id] = isCompleted(habit.id, date);
    }
    return status;
  }

  // 获取今日完成数
  int get todayCompletedCount {
    int count = 0;
    for (final habit in todayHabits) {
      if (isCompleted(habit.id, _selectedDate)) {
        count++;
      }
    }
    return count;
  }

  // 获取今日完成率
  double get todayCompletionRate {
    if (todayHabits.isEmpty) return 0;
    return todayCompletedCount / todayHabits.length;
  }

  // 获取某天有打卡记录的日期列表（用于日历标记）
  List<DateTime> getMarkedDates() {
    return _records
        .where((r) => r.count > 0)
        .map((r) => DateTime(r.date.year, r.date.month, r.date.day))
        .toSet()
        .toList();
  }

  // 获取某月的打卡数据统计
  Map<int, int> getMonthStats(int year, int month) {
    final stats = <int, int>{};
    final daysInMonth = DateHelper.getDaysInMonth(year, month);
    
    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(year, month, day);
      int completed = 0;
      for (final habit in _habits) {
        if (isCompleted(habit.id, date)) {
          completed++;
        }
      }
      if (completed > 0) {
        stats[day] = completed;
      }
    }
    
    return stats;
  }

  // 获取最近N天每天的完成数（用于趋势图）
  List<MapEntry<DateTime, int>> getDailyStats(int days) {
    final today = DateHelper.today();
    final stats = <MapEntry<DateTime, int>>[];
    
    for (int i = days - 1; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      int completed = 0;
      for (final habit in _habits) {
        if (isCompleted(habit.id, date)) {
          completed++;
        }
      }
      stats.add(MapEntry(date, completed));
    }
    
    return stats;
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
