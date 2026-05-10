class Achievement {
  final String id;
  final String title;
  final String description;
  final String icon;
  final int requiredDays;
  bool isUnlocked;
  DateTime? unlockedAt;

  Achievement({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.requiredDays,
    this.isUnlocked = false,
    this.unlockedAt,
  });

  static List<Achievement> defaultAchievements = [
    Achievement(
      id: 'streak_3',
      title: '初见成效',
      description: '连续打卡 3 天',
      icon: '🌱',
      requiredDays: 3,
    ),
    Achievement(
      id: 'streak_7',
      title: '一周坚持',
      description: '连续打卡 7 天',
      icon: '🌿',
      requiredDays: 7,
    ),
    Achievement(
      id: 'streak_14',
      title: '两周达人',
      description: '连续打卡 14 天',
      icon: '🌳',
      requiredDays: 14,
    ),
    Achievement(
      id: 'streak_30',
      title: '月度冠军',
      description: '连续打卡 30 天',
      icon: '🏆',
      requiredDays: 30,
    ),
    Achievement(
      id: 'streak_100',
      title: '百日大师',
      description: '连续打卡 100 天',
      icon: '👑',
      requiredDays: 100,
    ),
    Achievement(
      id: 'total_50',
      title: '半百打卡',
      description: '累计打卡 50 次',
      icon: '⭐',
      requiredDays: 50,
    ),
    Achievement(
      id: 'total_100',
      title: '百次打卡',
      description: '累计打卡 100 次',
      icon: '🌟',
      requiredDays: 100,
    ),
    Achievement(
      id: 'total_365',
      title: '年度坚持',
      description: '累计打卡 365 次',
      icon: '💎',
      requiredDays: 365,
    ),
  ];
}
