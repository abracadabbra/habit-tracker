class HabitRecord {
  final String id;
  final String habitId;
  final DateTime date;
  int count;        // 完成次数
  String? note;
  DateTime completedAt;

  HabitRecord({
    required this.id,
    required this.habitId,
    required this.date,
    this.count = 1,
    this.note,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'habitId': habitId,
      'date': date.toIso8601String(),
      'count': count,
      'note': note,
      'completedAt': completedAt.toIso8601String(),
    };
  }

  factory HabitRecord.fromMap(Map<String, dynamic> map) {
    return HabitRecord(
      id: map['id'],
      habitId: map['habitId'],
      date: DateTime.parse(map['date']),
      count: map['count'] ?? 1,
      note: map['note'],
      completedAt: DateTime.parse(map['completedAt']),
    );
  }
}
