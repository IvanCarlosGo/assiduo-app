import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../shared/models/attendance_status.dart';
import '../../../shared/models/lesson.dart';
import '../../../shared/widgets/badges.dart';

/// Linha de uma aula dentro de um tempo do horário.
class LessonTile extends StatelessWidget {
  const LessonTile({
    super.key,
    required this.lesson,
    required this.status,
    required this.scheduled,
    this.onTap,
  });

  final Lesson lesson;
  final AttendanceStatus status;

  /// Aula que ainda não começou (mostra "Agendada").
  final bool scheduled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final label = scheduled ? 'Agendada' : status.label;
    final color = scheduled ? AppColors.textSecondary : status.color;

    return Material(
      color: AppColors.surfaceMuted,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              ClassTag(lesson.className),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      lesson.subject,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${lesson.teacher.name} · ${lesson.room}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
