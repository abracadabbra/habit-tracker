import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../providers/habit_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('设置'),
      ),
      body: Consumer2<SettingsProvider, HabitProvider>(
        builder: (context, settings, habitProvider, _) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 外观
              _SectionHeader(title: '外观'),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('深色模式'),
                      subtitle: const Text('切换明暗主题'),
                      secondary: Icon(
                        settings.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                      ),
                      value: settings.isDarkMode,
                      onChanged: (value) => settings.setDarkMode(value),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 提醒
              _SectionHeader(title: '提醒'),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('每日提醒'),
                      subtitle: const Text('提醒你完成今日习惯'),
                      secondary: const Icon(Icons.notifications_outlined),
                      value: settings.notificationsEnabled,
                      onChanged: (value) => settings.setNotifications(value),
                    ),
                    if (settings.notificationsEnabled)
                      ListTile(
                        leading: const Icon(Icons.access_time),
                        title: const Text('提醒时间'),
                        subtitle: Text(
                          '${settings.reminderHour.toString().padLeft(2, '0')}:${settings.reminderMinute.toString().padLeft(2, '0')}',
                        ),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _showTimePicker(context, settings),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 数据
              _SectionHeader(title: '数据'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.info_outline),
                      title: const Text('习惯数量'),
                      trailing: Text('${habitProvider.habits.length}'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.check_circle_outline),
                      title: const Text('打卡记录'),
                      trailing: Text('${habitProvider.records.length}'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 关于
              _SectionHeader(title: '关于'),
              Card(
                child: Column(
                  children: [
                    const ListTile(
                      leading: Icon(Icons.apps),
                      title: Text('版本'),
                      trailing: Text('1.0.0'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.favorite_outline),
                      title: const Text('习惯打卡器'),
                      subtitle: const Text('坚持每一天，成就更好的自己'),
                      trailing: const Text('🎯', style: TextStyle(fontSize: 24)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 危险操作
              Card(
                child: ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text(
                    '清除所有数据',
                    style: TextStyle(color: Colors.red),
                  ),
                  subtitle: const Text('删除所有习惯和打卡记录'),
                  onTap: () => _showClearDataDialog(context, habitProvider),
                ),
              ),
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }

  void _showTimePicker(BuildContext context, SettingsProvider settings) {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.reminderHour,
        minute: settings.reminderMinute,
      ),
    ).then((time) {
      if (time != null) {
        settings.setReminderTime(time.hour, time.minute);
      }
    });
  }

  void _showClearDataDialog(BuildContext context, HabitProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('清除所有数据'),
        content: const Text('此操作不可撤销，确定要删除所有习惯和打卡记录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              // TODO: implement clear all
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('功能开发中...')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('确定清除'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
}
