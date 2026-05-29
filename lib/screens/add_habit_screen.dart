import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/habit.dart';
import '../providers/habit_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/day_selector.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key, this.habit});

  final Habit? habit;

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _nameController = TextEditingController();
  static const _icons = [
    '💪', '📚', '🧘', '💧', '🏃', '😴', '🥗', '✍️',
    '🎯', '🎸', '🧹', '💊', '🚭', '📵', '🧠', '❤️',
  ];
  static const _colors = [
    '#7F77DD', '#FF6B35', '#1D9E75', '#FFC107',
    '#E53935', '#42A5F5', '#AB47BC', '#26A69A',
  ];

  String _selectedIcon = '💪';
  String _selectedColor = '#7F77DD';
  String _frequencyMode = 'daily';
  List<int> _selectedDays = [0, 1, 2, 3, 4, 5, 6];
  TimeOfDay? _reminderTime;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final habit = widget.habit;
    if (habit != null) {
      _nameController.text = habit.name;
      _selectedIcon = habit.icon;
      _selectedColor = habit.color;
      _selectedDays = List.from(habit.frequency);
      _reminderTime = habit.reminderTime;
      if (_selectedDays.length == 7) {
        _frequencyMode = 'daily';
      } else if (_selectedDays.length == 1) {
        _frequencyMode = 'weekly';
      } else {
        _frequencyMode = 'custom';
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 9, minute: 0),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(primary: AppColors.primary),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _reminderTime = picked);
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name')),
      );
      return;
    }

    final provider = context.read<HabitProvider>();
    if (_isEditing) {
      await provider.updateHabit(
        widget.habit!.copyWith(
          name: name,
          icon: _selectedIcon,
          color: _selectedColor,
          frequency: _selectedDays,
          reminderTime: _reminderTime,
          clearReminder: _reminderTime == null,
        ),
      );
    } else {
      await provider.addHabit(
        name: name,
        icon: _selectedIcon,
        color: _selectedColor,
        frequency: _selectedDays,
        reminderTime: _reminderTime,
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  void _setFrequencyMode(String mode) {
    setState(() {
      _frequencyMode = mode;
      switch (mode) {
        case 'daily':
          _selectedDays = [0, 1, 2, 3, 4, 5, 6];
        case 'weekly':
          _selectedDays = [DateTime.now().weekday - 1];
        case 'custom':
          _selectedDays = [0, 1, 2, 3, 4, 5, 6];
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Habit' : 'Add Habit'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          if (_isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outline, color: AppColors.danger),
              onPressed: () async {
                final navigator = Navigator.of(context);
                await context.read<HabitProvider>().deleteHabit(widget.habit!.id);
                navigator.pop();
              },
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Habit name', style: _labelStyle(context)),
            const SizedBox(height: 8),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: AppColors.textPrimary),
              decoration: const InputDecoration(hintText: 'e.g. Morning run'),
            ),
            const SizedBox(height: 24),
            Text('Icon', style: _labelStyle(context)),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: _icons.length,
              itemBuilder: (context, index) {
                final icon = _icons[index];
                final selected = icon == _selectedIcon;
                return GestureDetector(
                  onTap: () => setState(() => _selectedIcon = icon),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary.withValues(alpha: 0.3) : AppColors.card,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(icon, style: const TextStyle(fontSize: 22)),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text('Color', style: _labelStyle(context)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _colors.map((hex) {
                final selected = hex == _selectedColor;
                final color = Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = hex),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected ? AppColors.textPrimary : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            Text('Frequency', style: _labelStyle(context)),
            const SizedBox(height: 12),
            Row(
              children: [
                _freqChip('Daily', 'daily'),
                const SizedBox(width: 8),
                _freqChip('Weekly', 'weekly'),
                const SizedBox(width: 8),
                _freqChip('Custom', 'custom'),
              ],
            ),
            if (_frequencyMode == 'custom') ...[
              const SizedBox(height: 16),
              DaySelector(
                selectedDays: _selectedDays,
                onChanged: (days) => setState(() => _selectedDays = days),
              ),
            ],
            const SizedBox(height: 24),
            Text('Reminder', style: _labelStyle(context)),
            const SizedBox(height: 12),
            InkWell(
              onTap: _pickTime,
              borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_outlined, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _reminderTime == null
                            ? 'No reminder'
                            : _reminderTime!.format(context),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                    if (_reminderTime != null)
                      IconButton(
                        icon: const Icon(Icons.clear, size: 20),
                        onPressed: () => setState(() => _reminderTime = null),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Update Habit' : 'Save Habit'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  TextStyle? _labelStyle(BuildContext context) {
    return Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        );
  }

  Widget _freqChip(String label, String value) {
    final selected = _frequencyMode == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => _setFrequencyMode(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.card,
            borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
            border: Border.all(color: selected ? AppColors.primary : AppColors.border),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: selected ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}
