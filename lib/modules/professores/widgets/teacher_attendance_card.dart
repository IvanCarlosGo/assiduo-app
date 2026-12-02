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

    return SizedBox(
      height: 46,
      child: Row(
        children: [
          Flexible(
            child: StatusBadge(
              label: label,
              icon: status.icon,
              background: status.softColor,
              foreground: status.color,
              radius: 12,
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              fontSize: 15,
            ),
          ),
          const Spacer(),
          TextButton.icon(
            onPressed: () => AttendanceActions.showActions(context, lesson),
            icon: const Icon(Icons.edit_outlined, size: 18),
            label: const Text('Alterar'),
          ),
        ],
      ),
    );
  }
}
