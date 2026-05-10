import 'package:intl/intl.dart';

class DateHelper {
  // 获取今天日期 (去掉时分秒)
  static DateTime today() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  // 格式化日期
  static String formatDate(DateTime date, {String format = 'yyyy-MM-dd'}) {
    return DateFormat(format).format(date);
  }

  // 获取星期几
  static String getWeekdayName(int weekday) {
    const names = ['周一', '周二', '周三', '周四', '周五', '周六', '周日'];
    return names[weekday - 1];
  }

  // 获取星期几（短）
  static String getWeekdayShort(int weekday) {
    const names = ['一', '二', '三', '四', '五', '六', '日'];
    return names[weekday - 1];
  }

  // 计算连续天数
  static int calculateStreak(List<DateTime> dates) {
    if (dates.isEmpty) return 0;
    
    // 排序
    final sorted = dates.map((d) => DateTime(d.year, d.month, d.day)).toList()
      ..sort((a, b) => b.compareTo(a));
    
    // 去重
    final unique = sorted.toSet().toList()..sort((a, b) => b.compareTo(a));
    
    int streak = 1;
    for (int i = 1; i < unique.length; i++) {
      final diff = unique[i - 1].difference(unique[i]).inDays;
      if (diff == 1) {
        streak++;
      } else {
        break;
      }
    }
    
    // 检查今天是否在内
    final today = DateHelper.today();
    if (unique.first != today && unique.first != today.subtract(const Duration(days: 1))) {
      return 0;
    }
    
    return streak;
  }

  // 获取两个日期之间的天数列表
  static List<DateTime> getDaysBetween(DateTime start, DateTime end) {
    final days = <DateTime>[];
    var current = DateTime(start.year, start.month, start.day);
    final endDate = DateTime(end.year, end.month, end.day);
    
    while (!current.isAfter(endDate)) {
      days.add(current);
      current = current.add(const Duration(days: 1));
    }
    
    return days;
  }

  // 获取本月天数
  static int getDaysInMonth(int year, int month) {
    return DateTime(year, month + 1, 0).day;
  }
}
