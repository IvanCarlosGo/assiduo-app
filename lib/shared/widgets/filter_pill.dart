import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

/// Botão de filtro em forma de pílula, com contador opcional.
class FilterPill extends StatelessWidget {
  const FilterPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.selectedColor,
  });

  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;
  final Color? selectedColor;

  @override
  Widget build(BuildContext context) {
    final selectedColor = this.selectedColor ?? AppColors.primary;
    final fg = selected ? Colors.white : AppColors.textPrimary;
    return Material(
      color: selected ? selectedColor : AppColors.surface,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? selectedColor : AppColors.border,
          width: 1.5,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: fg,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              if (count != null) ...[
                const SizedBox(width: 8),
                Text(
                  '$count',
                  style: TextStyle(
                    color: selected
                        ? Colors.white.withValues(alpha: 0.8)
                        : AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Linha horizontal de pílulas com scroll.
class FilterPillBar extends StatelessWidget {
  const FilterPillBar({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            children[i],
          ],
        ],
      ),
    );
  }
}
