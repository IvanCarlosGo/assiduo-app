import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/app_colors.dart';
import '../../../shared/models/lesson.dart';
import '../../../shared/widgets/filter_pill.dart';
import '../../../shared/widgets/page_layout.dart';
import '../../../utils/date_formatter.dart';
import '../controllers/aulas_decorrer_controller.dart';
import '../widgets/period_summary_card.dart';
import '../widgets/teacher_attendance_card.dart';

/// "Aulas a decorrer" — confirmação de presenças dos professores.
class AulasDecorrerPage extends GetView<AulasDecorrerController> {
  const AulasDecorrerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final now = controller.now;
        final period = controller.period;
        final summary = controller.summary;
        final filter = controller.filter.value;
        final visible = controller.visibleLessons;

        return PageListView(
          children: [
            PageHeader(
              title: 'Aulas a decorrer',
              subtitle: '${DateFormatter.weekdayDayMonth(now)} · '
                  '${DateFormatter.time(now)}',
              trailing: _BellButton(
                pending: summary.pending,
                absences: controller.weeklyAbsences,
              ),
            ),
            const SizedBox(height: 24),
            if (period == null)
              const EmptyState(
                icon: Icons.free_breakfast_outlined,
                title: 'Não há aulas a decorrer',
                message: 'Volte durante um tempo letivo para confirmar '
                    'as presenças dos professores.',
              )
            else ...[
              PeriodSummaryCard(period: period, now: now, summary: summary),
              const SizedBox(height: 24),
              FilterPillBar(
                children: [
                  FilterPill(
                    label: 'Todos',
                    count: summary.total,
                    selected: filter == AttendanceFilter.all,
                    onTap: () => controller.setFilter(AttendanceFilter.all),
                  ),
                  FilterPill(
                    label: 'Por confirmar',
                    count: summary.pending,
                    selected: filter == AttendanceFilter.pending,
                    onTap: () =>
                        controller.setFilter(AttendanceFilter.pending),
                  ),
                  FilterPill(
                    label: 'Faltas',
                    count: summary.absent,
                    selected: filter == AttendanceFilter.absent,
                    onTap: () => controller.setFilter(AttendanceFilter.absent),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              if (visible.isEmpty)
                EmptyState(
                  icon: filter == AttendanceFilter.absent
                      ? Icons.verified_outlined
                      : Icons.task_alt_rounded,
                  title: filter == AttendanceFilter.absent
                      ? 'Sem faltas neste tempo'
                      : 'Todas as presenças confirmadas',
                )
              else
                ResponsiveGrid(
                  minItemWidth: 380,
                  maxColumns: 2,
                  children: [
                    for (final lesson in visible)
                      TeacherAttendanceCard(
                        key: ValueKey(lesson.id),
                        lesson: lesson,
                      ),
                  ],
                ),
            ],
          ],
        );
      }),
    );
  }
}

class _BellButton extends StatelessWidget {
  const _BellButton({required this.pending, required this.absences});

  final int pending;
  final List<Lesson> absences;

  void _open(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notificações',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 8),
              if (pending > 0)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.schedule_rounded,
                      color: AppColors.warning),
                  title: Text('$pending presenças por confirmar'),
                  subtitle: const Text('Tempo letivo atual'),
                ),
              for (final l in absences.take(4))
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_busy_outlined,
                      color: AppColors.danger),
                  title: Text('Falta de ${l.teacher.name}'),
                  subtitle: Text(
                      '${l.subject} · ${l.className} · ${DateFormatter.dayMonth(l.date)}'),
                ),
              if (pending == 0 && absences.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Sem notificações.'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      shape: const CircleBorder(side: BorderSide(color: AppColors.border)),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _open(context),
        child: SizedBox(
          width: 60,
          height: 60,
          child: Badge(
            isLabelVisible: pending > 0,
            smallSize: 10,
            backgroundColor: AppColors.danger,
            alignment: const AlignmentDirectional(0.45, -0.5),
            child: const Center(
              child: Icon(Icons.notifications_none_rounded, size: 28),
            ),
          ),
        ),
      ),
    );
  }
}
