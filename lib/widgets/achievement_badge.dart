import 'package:flutter/material.dart';
import '../models/achievement.dart';

class AchievementBadge extends StatelessWidget {
  final Achievement achievement;
  final bool isSmall;

  const AchievementBadge({
    super.key,
    required this.achievement,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = isSmall ? 60.0 : 80.0;
    final iconSize = isSmall ? 24.0 : 32.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: achievement.isUnlocked
            ? Colors.amber.withOpacity(0.2)
            : Colors.grey.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(
          color: achievement.isUnlocked
              ? Colors.amber
              : Colors.grey.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              achievement.icon,
              style: TextStyle(
                fontSize: iconSize,
                color: achievement.isUnlocked ? null : Colors.grey,
              ),
            ),
            if (!isSmall) ...[
              const SizedBox(height: 2),
              Text(
                achievement.requiredDays.toString(),
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: achievement.isUnlocked
                      ? Colors.amber[800]
                      : Colors.grey,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
