import 'package:flutter/material.dart';

class AppConstants {
  // 应用名称
  static const String appName = '习惯打卡器';
  
  // 预设颜色
  static const List<Color> habitColors = [
    Color(0xFF6C63FF),  // 紫色
    Color(0xFFFF6B6B),  // 红色
    Color(0xFF4ECDC4),  // 青色
    Color(0xFFFFE66D),  // 黄色
    Color(0xFF95E1D3),  // 薄荷绿
    Color(0xFFF38181),  // 珊瑚红
    Color(0xFFAA96DA),  // 淡紫
    Color(0xFFFCBAD3),  // 粉色
    Color(0xFFA8D8EA),  // 天蓝
    Color(0xFFFF9A76),  // 橙色
    Color(0xFF88D8B0),  // 浅绿
    Color(0xFFFFD93D),  // 金色
  ];

  // 预设图标 (emoji)
  static const List<String> habitIcons = [
    '🏃', '💪', '🧘', '📚', '✍️', '💧', '🥗', '😴',
    '🎯', '💡', '🎵', '🎨', '📝', '💊', '🧹', '🌿',
    '☕', '🍵', '🚶', '🏊', '🚴', '🏋️', '🧠', '❤️',
    '🌅', '📱', '🎮', '💻', '📖', '✏️', '🎤', '🎸',
  ];

  // 预设习惯名称
  static const List<String> defaultHabitNames = [
    '早起', '运动', '阅读', '喝水', '冥想', '写日记',
    '学习', '散步', '早睡', '吃水果', '背单词', '练字',
  ];
}
