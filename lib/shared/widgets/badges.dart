import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

/// Etiqueta arredondada (ex.: "Concluído", "Agora", "Sala 11").
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    this.background = AppColors.neutralSoft,
    this.foreground = AppColors.textPrimary,
    this.icon,
    this.radius = 999,
    this.padding = const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
    this.fontSize = 15,
  });

  final String label;
  final Color background;
  final Color foreground;
  final IconData? icon;
  final double radius;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: fontSize + 2, color: foreground),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: foreground,
                fontWeight: FontWeight.w600,
                fontSize: fontSize,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Etiqueta de sala (cinzenta, cantos suaves).
class RoomBadge extends StatelessWidget {
  const RoomBadge(this.room, {super.key});

  final String room;

  @override
  Widget build(BuildContext context) {
    return StatusBadge(
      label: room,
      background: AppColors.surfaceMuted,
      radius: 8,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      fontSize: 14,
    );
  }
}

/// Etiqueta de turma (azul claro) — ex.: "10ºA".
class ClassTag extends StatelessWidget {
  const ClassTag(this.className, {super.key});

  final String className;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minWidth: 64),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        className,
        style: TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
      ),
    );
  }
}
