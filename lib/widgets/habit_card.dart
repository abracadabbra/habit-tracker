import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/habit.dart';
import '../screens/add_habit_screen.dart';

class HabitCard extends StatelessWidget {
  final Habit habit;
  final bool isCompleted;
  final int completionCount;
  final VoidCallback onCheckIn;
  final VoidCallback onCheckOut;
  final int streak;

  const HabitCard({
    super.key,
    required this.habit,
    required this.isCompleted,
    required this.completionCount,
    required this.onCheckIn,
    required this.onCheckOut,
    required this.streak,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddHabitScreen(editHabit: habit),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: isCompleted
              ? Border.all(color: habit.color.withOpacity(0.3), width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // 图标
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                if (isCompleted) {
                  onCheckOut();
                } else {
                  onCheckIn();
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? habit.color
                      : habit.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: isCompleted
                      ? const Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 28,
                        )
                      : Text(
                          habit.icon,
                          style: const TextStyle(fontSize: 26),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // 习惯信息
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    habit.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      decoration: isCompleted ? TextDecoration.lineThrough : null,
                      color: isCompleted ? Colors.grey : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      // 完成进度
                      if (habit.targetCount > 1) ...[
                        _buildProgressChip(),
                        const SizedBox(width: 8),
                      ],
                      // 连续天数
                      if (streak > 0) ...[
                        _buildStreakChip(),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // 打卡按钮
            _buildCheckButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isCompleted
            ? Colors.green.withOpacity(0.1)
            : Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$completionCount/${habit.targetCount}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: isCompleted ? Colors.green : Colors.grey,
        ),
      ),
    );
  }

  Widget _buildStreakChip() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🔥', style: TextStyle(fontSize: 10)),
          const SizedBox(width: 2),
          Text(
            '$streak 天',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Colors.orange,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckButton(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        if (isCompleted) {
          onCheckOut();
        } else {
          onCheckIn();
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: isCompleted
              ? habit.color
              : habit.color.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: isCompleted
                ? const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 24,
                    key: ValueKey('check'),
                  )
                : Icon(
                    Icons.add,
                    color: habit.color,
                    size: 24,
                    key: ValueKey('add'),
                  ),
          ),
        ),
      ),
    );
  }
}
