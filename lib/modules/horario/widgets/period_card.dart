import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/app_colors.dart';
import '../../../shared/controllers/attendance_controller.dart';
import '../../../shared/models/attendance_status.dart';
import '../../../shared/models/lesson.dart';
import '../../../shared/models/period.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/attendance_actions.dart';
import '../../../shared/widgets/badges.dart';
import '../../../shared/widgets/page_layout.dart';
import '../../../utils/date_formatter.dart';
import 'lesson_tile.dart';

/// Cartão de um tempo letivo no horário.
class PeriodCard extends StatelessWidget {
  const PeriodCard({
    super.key,
    required this.period,
    required this.state,
    required this.lessons,
    required this.now,
    required this.expanded,
    required this.onToggle,
  });

  final Period period;
  final PeriodState state;
  final List<Lesson> lessons;
  final DateTime now;
  final bool expanded;
  final VoidCallback onToggle;

  bool get _isCurrent => state == PeriodState.current;

  @override
  Widget build(BuildContext context) => Obx(() => _buildCard(context));

  Widget _buildCard(BuildContext context) {
    final ctrl = AttendanceController.to;
    final summary = ctrl.summarize(lessons);
    final showLessons = _isCurrent || expanded;

    return AppCard(
      radius: 24,
      padding: const EdgeInsets.all(24),
      borderColor: _isCurrent ? AppColors.primary : AppColors.border,
      borderWidth: _isCurrent ? 2.2 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 84,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      DateFormatter.minutes(period.start),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      DateFormatter.minutes(period.end),
                      style: const TextStyle(
                        fontSize: 17,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      period.label,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    _Subtitle(state: state, summary: summary, period: period, now: now),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _StateBadge(state: state),
            ],
          ),
          if (showLessons) ...[
            const SizedBox(height: 20),
            ResponsiveGrid(
              minItemWidth: 360,
              maxColumns: 2,
              spacing: 12,
              children: [
                for (final lesson in lessons)
                  LessonTile(
                    lesson: lesson,
                    status: ctrl.statusOf(lesson),
                    scheduled: state == PeriodState.upcoming,
                    onTap: state == PeriodState.upcoming
                        ? null
                        : () => AttendanceActions.showActions(context, lesson),
                  ),
              ],
            ),
          ],
          if (!_isCurrent) ...[
            const SizedBox(height: 20),
            SizedBox(
              height: 56,
              child: OutlinedButton(
                onPressed: onToggle,
                child: Text(
                  expanded
                      ? 'Ocultar aulas'
                      : 'Ver ${lessons.length} ${lessons.length == 1 ? 'aula' : 'aulas'}',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Subtitle extends StatelessWidget {
  const _Subtitle({
    required this.state,
    required this.summary,
    required this.period,
    required this.now,
  });

  final PeriodState state;
  final AttendanceSummary summary;
  final Period period;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 17);

    if (state == PeriodState.upcoming) {
      return Text(
        '${summary.total} ${summary.total == 1 ? 'aula' : 'aulas'}',
        style: style.copyWith(color: AppColors.textSecondary),
      );
    }

    final spans = <TextSpan>[];
    void add(String text, Color color) {
      if (spans.isNotEmpty) {
        spans.add(TextSpan(text: ' · ', style: TextStyle(color: color)));
      }
      spans.add(TextSpan(text: text, style: TextStyle(color: color)));
    }

    if (summary.pending > 0) {
      add('${summary.pending} por confirmar', AppColors.warning);
    }
    if (summary.present > 0) {
      add('${summary.present} ${summary.present == 1 ? 'presente' : 'presentes'}',
          AppColors.success);
    }
    if (summary.absent > 0) {
      add('${summary.absent} ${summary.absent == 1 ? 'falta' : 'faltas'}',
          AppColors.danger);
    }
    if (state == PeriodState.current) {
      final remaining = period.endOn(now).difference(now).inMinutes;
      add('faltam $remaining min',
          summary.pending > 0 ? AppColors.warning : AppColors.textSecondary);
    }

    return Text.rich(TextSpan(children: spans), style: style);
  }
}

class _StateBadge extends StatelessWidget {
  const _StateBadge({required this.state});

  final PeriodState state;

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      PeriodState.past => const StatusBadge(label: 'Concluído'),
      PeriodState.current => StatusBadge(
          label: 'Agora',
          background: AppColors.primary,
          foreground: Colors.white,
          fontSize: 16,
        ),
      PeriodState.upcoming => StatusBadge(
          label: 'Agendado',
          background: AppColors.primarySoft,
          foreground: AppColors.primary,
        ),
    };
  }
}

/// Linha discreta para o intervalo.
class BreakTile extends StatelessWidget {
  const BreakTile({super.key, required this.period});

  final Period period;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      child: Row(
        children: [
          const Icon(Icons.local_cafe_outlined,
              size: 20, color: AppColors.textSecondary),
          const SizedBox(width: 10),
          Text(
            '${DateFormatter.minutes(period.start)} – '
            '${DateFormatter.minutes(period.end)} · ${period.label}',
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(child: Divider()),
        ],
      ),
    );
  }
}
