import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../shared/widgets/marca.dart';
import '../../../shared/widgets/page_layout.dart';
import '../../../utils/date_formatter.dart';
import '../../../utils/responsive.dart';
import '../controllers/inicio_controller.dart';
import '../widgets/current_period_card.dart';
import '../widgets/upcoming_periods_card.dart';
import '../widgets/weekly_absences_card.dart';

/// Início (coordenação pedagógica).
class InicioPage extends GetView<InicioController> {
  const InicioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final now = controller.now;
        final user = controller.user;
        final current = controller.currentPeriod;
        final upcoming = controller.upcomingPeriods;

        final hero = current == null
            ? NoCurrentPeriodCard(next: controller.nextClassPeriod)
            : CurrentPeriodCard(
                period: current,
                now: now,
                summary: controller.currentSummary,
                onConfirm: controller.confirmPresences,
              );

        final upcomingCard = UpcomingPeriodsCard(
          periods: upcoming,
          lessonCount: controller.lessonCount,
        );
        final absences = controller.weeklyAbsences;
        final absencesCard = WeeklyAbsencesCard(
          absences: absences,
          reasons: [for (final l in absences) controller.reasonOf(l)],
        );

        return PageListView(
          children: [
            // Nos telemóveis não há navegação lateral: a escola aparece no topo
            if (context.isMobile && user != null) ...[
              CabecalhoEscola(escola: user.escola, logoSize: 64),
              const SizedBox(height: 20),
            ],
            PageHeader(
              title: 'Olá, ${user?.firstName ?? 'Maria'}!',
              subtitle: '${user?.role ?? 'Coordenação pedagógica'} · '
                  '${DateFormatter.weekdayDayMonth(now)}',
            ),
            const SizedBox(height: 28),
            hero,
            const SizedBox(height: 20),
            if (context.isMobile) ...[
              upcomingCard,
              const SizedBox(height: 20),
              absencesCard,
            ] else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: upcomingCard),
                  const SizedBox(width: 20),
                  Expanded(child: absencesCard),
                ],
              ),
          ],
        );
      }),
    );
  }
}
