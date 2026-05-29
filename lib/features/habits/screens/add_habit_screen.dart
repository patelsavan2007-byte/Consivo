import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/page_transitions.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../services/notification_service.dart';
import '../models/habit.dart';
import '../providers/habits_provider.dart';

const _emojiOptions = [
  '🏃', '💪', '🧘', '🚴', '🏊', '🥗', '💧', '😴', '📚', '✍️',
  '🎯', '🧠', '💊', '🦷', '🧹', '📵', '☕', '🎸', '💻', '📝',
  '🌅', '🌙', '❤️', '🌿', '🏋️', '📖', '🎨', '🧘‍♀️', '🚶', '🏆',
];

const _colorOptions = [
  '#4A9EFF', '#FF6B22', '#3DD68C', '#FF5C5C', '#A855F7',
  '#F59E0B', '#EC4899', '#14B8A6',
];

class AddHabitScreen extends ConsumerStatefulWidget {
  const AddHabitScreen({super.key, this.habit});

  final Habit? habit;

  @override
  ConsumerState<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends ConsumerState<AddHabitScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _unitController;
  late final TextEditingController _targetController;

  late HabitType _type;
  late String _icon;
  late String _colorHex;
  late Set<int> _frequency;
  late bool _reminderOn;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 7, minute: 0);
  bool _saving = false;

  bool get _isEdit => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final h = widget.habit;
    _nameController = TextEditingController(text: h?.name ?? '');
    _unitController = TextEditingController(text: h?.unit ?? 'km');
    _targetController = TextEditingController(
      text: h?.targetValue.toString() ?? '1',
    );
    _type = h?.type ?? HabitType.yesNo;
    _icon = h?.icon ?? '🎯';
    _colorHex = h?.colorHex ?? '#4A9EFF';
    _frequency = h?.frequency.toSet() ?? {0, 1, 2, 3, 4, 5, 6};
    _reminderOn = h?.reminderTime != null;
    if (h?.reminderTime != null) {
      final parts = h!.reminderTime!.split(':');
      _reminderTime = TimeOfDay(
        hour: int.tryParse(parts[0]) ?? 7,
        minute: int.tryParse(parts[1]) ?? 0,
      );
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _unitController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  String? _reminderString() {
    if (!_reminderOn) return null;
    final h = _reminderTime.hour.toString().padLeft(2, '0');
    final m = _reminderTime.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a habit name')),
      );
      return;
    }
    if (_frequency.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one day')),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      final habit = Habit(
        id: widget.habit?.id ?? '',
        name: name,
        icon: _icon,
        colorHex: _colorHex,
        type: _type,
        unit: _unitController.text.trim(),
        targetValue: double.tryParse(_targetController.text) ?? 1,
        frequency: _frequency.toList()..sort(),
        reminderTime: _reminderString(),
        createdAt: widget.habit?.createdAt ?? DateTime.now(),
        isActive: true,
        currentStreak: widget.habit?.currentStreak ?? 0,
        bestStreak: widget.habit?.bestStreak ?? 0,
      );

      final id = await ref.read(firestoreServiceProvider).saveHabit(
            habit,
            isNew: !_isEdit,
          );

      final saved = Habit(
        id: id,
        name: habit.name,
        icon: habit.icon,
        colorHex: habit.colorHex,
        type: habit.type,
        unit: habit.unit,
        targetValue: habit.targetValue,
        frequency: habit.frequency,
        reminderTime: habit.reminderTime,
        createdAt: habit.createdAt,
        currentStreak: habit.currentStreak,
        bestStreak: habit.bestStreak,
      );
      if (_reminderOn) {
        await NotificationService.scheduleHabitReminder(saved);
      } else {
        await NotificationService.cancelHabitReminder(id);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Habit' : 'New Habit'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.horizontal),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Habit name'),
            ),
            const SizedBox(height: 20),
            Text('Type', style: AppTextStyles.body(context).copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _TypeCard(
                    title: 'Yes or No',
                    subtitle: 'Did you do it?',
                    selected: _type == HabitType.yesNo,
                    onTap: () => setState(() => _type = HabitType.yesNo),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _TypeCard(
                    title: 'Measurable',
                    subtitle: 'How much?',
                    selected: _type == HabitType.measurable,
                    onTap: () => setState(() => _type = HabitType.measurable),
                  ),
                ),
              ],
            ),
            if (_type == HabitType.measurable) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _unitController,
                      decoration: const InputDecoration(labelText: 'Unit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _targetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Target'),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 20),
            Text('Icon', style: AppTextStyles.body(context).copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            SizedBox(
              height: 160,
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 6,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: _emojiOptions.length,
                itemBuilder: (_, i) {
                  final emoji = _emojiOptions[i];
                  final selected = emoji == _icon;
                  return GestureDetector(
                    onTap: () => setState(() => _icon = emoji),
                    child: Container(
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary.withValues(alpha: 0.2)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: selected ? AppColors.primary : AppColors.border,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(emoji, style: const TextStyle(fontSize: 22)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Text('Color', style: AppTextStyles.body(context).copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: _colorOptions.map((hex) {
                final color = Color(int.parse('FF${hex.replaceFirst('#', '')}', radix: 16));
                final selected = hex == _colorHex;
                return GestureDetector(
                  onTap: () => setState(() => _colorHex = hex),
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: selected
                          ? Border.all(color: AppColors.textPrimary, width: 2)
                          : null,
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text('Frequency', style: AppTextStyles.body(context).copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(7, (i) {
                final labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                final selected = _frequency.contains(i);
                return GestureDetector(
                  onTap: () => setState(() {
                    if (selected) {
                      _frequency.remove(i);
                    } else {
                      _frequency.add(i);
                    }
                  }),
                  child: Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: selected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      labels[i],
                      style: TextStyle(
                        color: selected ? Colors.white : AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text('Reminder', style: AppTextStyles.body(context).copyWith(fontWeight: FontWeight.w600)),
                const Spacer(),
                Switch(
                  value: _reminderOn,
                  onChanged: (v) => setState(() => _reminderOn = v),
                  activeTrackColor: AppColors.primary,
                ),
              ],
            ),
            if (_reminderOn)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  _reminderTime.format(context),
                  style: AppTextStyles.body(context),
                ),
                trailing: const Icon(Icons.access_time, color: AppColors.primary),
                onTap: () async {
                  final picked = await showTimePicker(
                    context: context,
                    initialTime: _reminderTime,
                  );
                  if (picked != null) setState(() => _reminderTime = picked);
                },
              ),
            const SizedBox(height: 24),
            CustomButton(
              label: 'Save Habit',
              isLoading: _saving,
              onPressed: _save,
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: AppTextStyles.body(context).copyWith(fontWeight: FontWeight.w600)),
            Text(subtitle, style: AppTextStyles.caption(context)),
          ],
        ),
      ),
    );
  }
}

void openAddHabitScreen(BuildContext context, {Habit? habit}) {
  Navigator.of(context).push(
    FadeSlidePageRoute(page: AddHabitScreen(habit: habit)),
  );
}
