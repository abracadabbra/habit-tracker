import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../providers/habit_provider.dart';
import '../utils/helpers.dart';

class CalendarScreen extends StatelessWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('日历'),
      ),
      body: Consumer<HabitProvider>(
        builder: (context, provider, _) {
          final markedDates = provider.getMarkedDates();
          
          return Column(
            children: [
              // 日历
              Card(
                margin: const EdgeInsets.all(16),
                child: TableCalendar(
                  locale: 'zh_CN',
                  firstDay: DateTime(2020),
                  lastDay: DateTime(2030),
                  focusedDay: provider.selectedDate,
                  selectedDayPredicate: (day) {
                    return isSameDay(provider.selectedDate, day);
                  },
                  onDaySelected: (selectedDay, focusedDay) {
                    provider.setSelectedDate(selectedDay);
                  },
                  calendarStyle: CalendarStyle(
                    todayDecoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    selectedDecoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    markerDecoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    markerSize: 6,
                    markersMaxCount: 3,
                  ),
                  headerStyle: const HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                  ),
                  calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, day, events) {
                      final dateOnly = DateTime(day.year, day.month, day.day);
                      final hasRecord = markedDates.any(
                        (d) => d.year == dateOnly.year && 
                               d.month == dateOnly.month && 
                               d.day == dateOnly.day,
                      );
                      if (hasRecord) {
                        return Positioned(
                          bottom: 4,
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primary,
                              shape: BoxShape.circle,
                            ),
                          ),
                        );
                      }
                      return null;
                    },
                  ),
                ),
              ),
              
              // 选中日期的习惯完成情况
              Expanded(
                child: _buildDayDetail(context, provider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDayDetail(BuildContext context, HabitProvider provider) {
    final date = provider.selectedDate;
    final habits = provider.todayHabits;

    if (habits.isEmpty) {
      return const Center(
        child: Text('暂无习惯数据'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: habits.length,
      itemBuilder: (context, index) {
        final habit = habits[index];
        final isCompleted = provider.isCompleted(habit.id, date);
        final count = provider.getCompletionCount(habit.id, date);

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: habit.color.withOpacity(isCompleted ? 1.0 : 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  habit.icon,
                  style: TextStyle(
                    fontSize: 20,
                    color: isCompleted ? Colors.white : null,
                  ),
                ),
              ),
            ),
            title: Text(
              habit.name,
              style: TextStyle(
                decoration: isCompleted ? TextDecoration.lineThrough : null,
                color: isCompleted ? Colors.grey : null,
              ),
            ),
            subtitle: Text(
              isCompleted ? '已完成 $count/${habit.targetCount} 次' : '未完成',
              style: TextStyle(
                color: isCompleted ? Colors.green : Colors.grey,
                fontSize: 12,
              ),
            ),
            trailing: Icon(
              isCompleted ? Icons.check_circle : Icons.circle_outlined,
              color: isCompleted ? Colors.green : Colors.grey,
            ),
          ),
        );
      },
    );
  }
}
