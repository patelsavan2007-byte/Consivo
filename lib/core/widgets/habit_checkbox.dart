import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class HabitCheckbox extends StatefulWidget {
  const HabitCheckbox({
    super.key,
    required this.checked,
    required this.onTap,
    this.missed = false,
    this.color = AppColors.primary,
  });

  final bool checked;
  final bool missed;
  final VoidCallback onTap;
  final Color color;

  @override
  State<HabitCheckbox> createState() => _HabitCheckboxState();
}

class _HabitCheckboxState extends State<HabitCheckbox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scale = Tween<double>(begin: 1, end: 1.25).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    _controller.forward(from: 0).then((_) => _controller.reverse());
    widget.onTap();
  }

  @override
  Widget build(BuildContext context) {
    final bg = widget.checked
        ? AppColors.success
        : widget.missed
            ? AppColors.danger.withValues(alpha: 0.15)
            : Colors.transparent;

    final borderColor = widget.checked
        ? AppColors.success
        : widget.missed
            ? AppColors.danger
            : AppColors.border;

    return GestureDetector(
      onTap: _handleTap,
      child: ScaleTransition(
        scale: _scale,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: bg,
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Center(
            child: widget.checked
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : widget.missed
                    ? const Icon(Icons.close, size: 14, color: AppColors.danger)
                    : null,
          ),
        ),
      ),
    );
  }
}
