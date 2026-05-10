import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class AddHabitScreen extends StatefulWidget {
  final Habit? editHabit;

  const AddHabitScreen({super.key, this.editHabit});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _nameController = TextEditingController();
  final _noteController = TextEditingController();
  
  String _selectedIcon = '✨';
  int _selectedColorIndex = 0;
  HabitFrequency _frequency = HabitFrequency.daily;
  List<int> _selectedWeekdays = [1, 2, 3, 4, 5, 6, 7];
  int _targetCount = 1;

  bool get isEditing => widget.editHabit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final habit = widget.editHabit!;
      _nameController.text = habit.name;
      _noteController.text = habit.note ?? '';
      _selectedIcon = habit.icon;
      _selectedColorIndex = AppConstants.habitColors.indexWhere(
        (c) => c.value == habit.colorValue,
      );
      if (_selectedColorIndex == -1) _selectedColorIndex = 0;
      _frequency = habit.frequency;
      _selectedWeekdays = List.from(habit.weekdays);
      _targetCount = habit.targetCount;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '编辑习惯' : '新建习惯'),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: _deleteHabit,
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 预览卡片
            _buildPreviewCard(),
            const SizedBox(height: 24),

            // 习惯名称
            Text('习惯名称', style: _sectionTitleStyle()),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              decoration: InputDecoration(
                hintText: '例如：早起、运动、阅读...',
                prefixIcon: GestureDetector(
                  onTap: _showIconPicker,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    child: Text(_selectedIcon, style: const TextStyle(fontSize: 24)),
                  ),
                ),
              ),
              maxLength: 20,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),

            // 快捷名称
            _buildQuickNames(),
            const SizedBox(height: 24),

            // 选择图标
            Text('选择图标', style: _sectionTitleStyle()),
            const SizedBox(height: 8),
            _buildIconGrid(),
            const SizedBox(height: 24),

            // 选择颜色
            Text('选择颜色', style: _sectionTitleStyle()),
            const SizedBox(height: 8),
            _buildColorGrid(),
            const SizedBox(height: 24),

            // 频率
            Text('打卡频率', style: _sectionTitleStyle()),
            const SizedBox(height: 8),
            _buildFrequencySelector(),
            const SizedBox(height: 16),

            // 每周选择器（仅每周模式显示）
            if (_frequency == HabitFrequency.weekly) ...[
              _buildWeekdaySelector(),
              const SizedBox(height: 16),
            ],

            // 目标次数
            Text('每日目标', style: _sectionTitleStyle()),
            const SizedBox(height: 8),
            _buildTargetSelector(),
            const SizedBox(height: 24),

            // 备注
            Text('备注（可选）', style: _sectionTitleStyle()),
            const SizedBox(height: 8),
            TextField(
              controller: _noteController,
              decoration: const InputDecoration(
                hintText: '添加备注信息...',
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 32),

            // 保存按钮
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _saveHabit,
                child: Text(isEditing ? '保存修改' : '创建习惯'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // 预览卡片
  Widget _buildPreviewCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.habitColors[_selectedColorIndex].withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppConstants.habitColors[_selectedColorIndex].withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppConstants.habitColors[_selectedColorIndex],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(_selectedIcon, style: const TextStyle(fontSize: 28)),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _nameController.text.isEmpty ? '习惯名称' : _nameController.text,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getFrequencyText(),
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 快捷名称
  Widget _buildQuickNames() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: AppConstants.defaultHabitNames.map((name) {
        final isSelected = _nameController.text == name;
        return ChoiceChip(
          label: Text(name),
          selected: isSelected,
          onSelected: (selected) {
            if (selected) {
              setState(() => _nameController.text = name);
            }
          },
        );
      }).toList(),
    );
  }

  // 图标网格
  Widget _buildIconGrid() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 8,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: AppConstants.habitIcons.length,
        itemBuilder: (context, index) {
          final icon = AppConstants.habitIcons[index];
          final isSelected = _selectedIcon == icon;
          return GestureDetector(
            onTap: () => setState(() => _selectedIcon = icon),
            child: Container(
              decoration: BoxDecoration(
                color: isSelected
                    ? AppConstants.habitColors[_selectedColorIndex].withOpacity(0.2)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
                border: isSelected
                    ? Border.all(
                        color: AppConstants.habitColors[_selectedColorIndex],
                        width: 2,
                      )
                    : null,
              ),
              child: Center(
                child: Text(icon, style: const TextStyle(fontSize: 22)),
              ),
            ),
          );
        },
      ),
    );
  }

  // 颜色网格
  Widget _buildColorGrid() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
        ),
        itemCount: AppConstants.habitColors.length,
        itemBuilder: (context, index) {
          final color = AppConstants.habitColors[index];
          final isSelected = _selectedColorIndex == index;
          return GestureDetector(
            onTap: () => setState(() => _selectedColorIndex = index),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: isSelected
                    ? Border.all(color: Colors.white, width: 3)
                    : null,
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: color.withOpacity(0.5),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ]
                    : null,
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : null,
            ),
          );
        },
      ),
    );
  }

  // 频率选择器
  Widget _buildFrequencySelector() {
    return Row(
      children: HabitFrequency.values.map((freq) {
        final isSelected = _frequency == freq;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _frequency = freq),
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 4),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? Theme.of(context).colorScheme.primary
                    : Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(12),
                border: isSelected
                    ? null
                    : Border.all(color: Colors.grey.withOpacity(0.2)),
              ),
              child: Center(
                child: Text(
                  _getFrequencyLabel(freq),
                  style: TextStyle(
                    color: isSelected ? Colors.white : null,
                    fontWeight: isSelected ? FontWeight.w600 : null,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // 星期选择器
  Widget _buildWeekdaySelector() {
    final weekdays = ['一', '二', '三', '四', '五', '六', '日'];
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: List.generate(7, (index) {
        final day = index + 1; // 1=周一 ... 7=周日
        final isSelected = _selectedWeekdays.contains(day);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                _selectedWeekdays.remove(day);
              } else {
                _selectedWeekdays.add(day);
              }
            });
          },
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppConstants.habitColors[_selectedColorIndex]
                  : Colors.transparent,
              shape: BoxShape.circle,
              border: isSelected
                  ? null
                  : Border.all(color: Colors.grey.withOpacity(0.3)),
            ),
            child: Center(
              child: Text(
                weekdays[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : null,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  // 目标次数选择器
  Widget _buildTargetSelector() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: _targetCount > 1
                ? () => setState(() => _targetCount--)
                : null,
            icon: const Icon(Icons.remove_circle_outline),
            iconSize: 32,
          ),
          const SizedBox(width: 24),
          Column(
            children: [
              Text(
                '$_targetCount',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '次/天',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(width: 24),
          IconButton(
            onPressed: _targetCount < 99
                ? () => setState(() => _targetCount++)
                : null,
            icon: const Icon(Icons.add_circle_outline),
            iconSize: 32,
          ),
        ],
      ),
    );
  }

  String _getFrequencyText() {
    switch (_frequency) {
      case HabitFrequency.daily:
        return '每天 · $_targetCount 次';
      case HabitFrequency.weekly:
        return '每周 ${_selectedWeekdays.map((d) => DateHelper.getWeekdayShort(d)).join("、")} · $_targetCount 次';
      case HabitFrequency.monthly:
        return '每月 · $_targetCount 次';
    }
  }

  String _getFrequencyLabel(HabitFrequency freq) {
    switch (freq) {
      case HabitFrequency.daily:
        return '每天';
      case HabitFrequency.weekly:
        return '每周';
      case HabitFrequency.monthly:
        return '每月';
    }
  }

  TextStyle? _sectionTitleStyle() {
    return Theme.of(context).textTheme.titleSmall?.copyWith(
      fontWeight: FontWeight.w600,
      color: Theme.of(context).textTheme.bodySmall?.color,
    );
  }

  void _showIconPicker() {
    // Already shown in the grid below
  }

  void _saveHabit() {
    if (_nameController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入习惯名称')),
      );
      return;
    }

    final provider = context.read<HabitProvider>();

    if (isEditing) {
      final habit = widget.editHabit!;
      habit.name = _nameController.text.trim();
      habit.icon = _selectedIcon;
      habit.colorValue = AppConstants.habitColors[_selectedColorIndex].value;
      habit.frequency = _frequency;
      habit.weekdays = _selectedWeekdays;
      habit.targetCount = _targetCount;
      habit.note = _noteController.text.trim().isEmpty
          ? null
          : _noteController.text.trim();
      provider.updateHabit(habit);
    } else {
      provider.addHabit(
        name: _nameController.text.trim(),
        icon: _selectedIcon,
        colorValue: AppConstants.habitColors[_selectedColorIndex].value,
        frequency: _frequency,
        weekdays: _selectedWeekdays,
        targetCount: _targetCount,
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );
    }

    Navigator.pop(context);
  }

  void _deleteHabit() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除习惯'),
        content: Text('确定要删除「${widget.editHabit!.name}」吗？\n所有打卡记录也会被删除。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context.read<HabitProvider>().deleteHabit(widget.editHabit!.id);
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
