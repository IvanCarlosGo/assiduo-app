import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/app_colors.dart';
import '../../../shared/controllers/attendance_controller.dart';
import '../../../shared/models/attendance_status.dart';
import '../../../shared/models/lesson.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/attendance_actions.dart';
import '../../../shared/widgets/badges.dart';
import '../../../shared/widgets/initials_avatar.dart';

/// Cartão de um professor em aula com as ações Presente / Marcar falta.
class TeacherAttendanceCard extends StatelessWidget {
  const TeacherAttendanceCard({super.key, required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) => Obx(() => _buildCard(context));

  Widget _buildCard(BuildContext context) {
    final ctrl = AttendanceController.to;
    final status = ctrl.statusOf(lesson);

    return AppCard(
      radius: 22,
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InitialsAvatar(initials: lesson.teacher.initials, size: 64),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    Text(
                      lesson.teacher.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${lesson.subject} · ${lesson.className}',
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              RoomBadge(lesson.room),
            ],
          ),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: status == AttendanceStatus.pending
                ? _PendingActions(lesson: lesson)
                : _Decided(
                    lesson: lesson,
                    status: status,
                    reason: ctrl.reasonOf(lesson),
                  ),
          ),
        ],
      ),
    );
  }
}

class _PendingActions extends StatelessWidget {
  const _PendingActions({required this.lesson});

  final Lesson lesson;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 46,
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: () => AttendanceActions.markAbsent(context, lesson),
        icon: const Icon(Icons.close_rounded),
        label: const Text('Marcar falta', overflow: TextOverflow.ellipsis),
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.danger,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _Decided extends StatelessWidget {
  const _Decided({
    required this.lesson,
    required this.status,
    required this.reason,
  });

  final Lesson lesson;
  final AttendanceStatus status;
  final String? reason;

  @override
  Widget build(BuildContext context) {
    final label = status == AttendanceStatus.absent && reason != null
        ? '${status.label} · $reason'
        : status.label;

    // Mesma altura e largura do botão "Marcar falta" que ocupava este lugar:
    // o estado preenche a linha e "Alterar" fica ao lado, do mesmo tamanho.
    return SizedBox(
      height: 46,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: status.softColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: status.color.withValues(alpha: 0.25)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(status.icon, size: 20, color: status.color),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: status.color,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: () => AttendanceActions.showActions(context, lesson),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Alterar'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.textSecondary, width: 0.8),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
