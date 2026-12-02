import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

class InitialsAvatar extends StatelessWidget {
  const InitialsAvatar({
    super.key,
    required this.initials,
    this.size = 52,
    this.background,
    this.foreground,
  });

  /// Variante vermelha usada na lista de faltas.
  const InitialsAvatar.danger({super.key, required this.initials, this.size = 52})
      : background = AppColors.dangerSoft,
        foreground = AppColors.danger;

  final String initials;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background ?? AppColors.primarySoft, shape: BoxShape.circle),
      child: Text(
        initials,
        style: TextStyle(
          color: foreground ?? AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}
