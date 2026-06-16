import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ConsivoLogo extends StatelessWidget {
  const ConsivoLogo({
    super.key,
    this.size = 64,
    this.color,
  });

  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final logoColor = color ?? AppColors.primary;
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: logoColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(size * 0.25),
        border: Border.all(color: logoColor, width: size * 0.05),
      ),
      child: Center(
        child: Text(
          'C',
          style: TextStyle(
            color: logoColor,
            fontSize: size * 0.6,
            fontWeight: FontWeight.w900,
            fontFamily: 'Inter',
          ),
        ),
      ),
    );
  }
}
