import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/app_colors.dart';
import '../../../shared/data/school_repository.dart';
import '../../../shared/widgets/filter_pill.dart';
import '../../../shared/widgets/page_layout.dart';
import '../../../utils/date_formatter.dart';
import '../controllers/horario_controller.dart';
import '../widgets/day_selector.dart';
import '../widgets/period_card.dart';

class HorarioPage extends GetView<HorarioController> {
  const HorarioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() {
        final selectedDay = controller.selectedDay.value;
        final classFilter = controller.classFilter.value;

        final cards = <Widget>[];
        for (final period in controller.periods) {
          if (period.isBreak) {
            if (classFilter == null) cards.add(BreakTile(period: period));
            continue;
          }
          final lessons = controller.lessonsFor(period);
          if (lessons.isEmpty) continue;

          cards.add(PeriodCard(
            key: ValueKey(controller.keyFor(period)),
            period: period,
            state: controller.stateOf(period),
            lessons: lessons,
            now: controller.now,
            expanded: controller.isExpanded(period),
            onToggle: () => controller.toggle(period),
          ));
        }
        // Dia sem aulas: os intervalos sozinhos não dizem nada
        if (!cards.any((c) => c is PeriodCard)) cards.clear();

        return PageListView(
          children: [
            PageHeader(
              title: 'Horário',
              subtitle: '${DateFormatter.weekdayDayMonth(selectedDay)}'
                  '${controller.isToday ? ' · hoje' : ''}',
            ),
            const SizedBox(height: 20),
            DaySelector(
              days: controller.days,
              selected: selectedDay,
              onSelect: controller.selectDay,
            ),
            const SizedBox(height: 16),
            FilterPillBar(
              children: [
                FilterPill(
                  label: 'Todas',
                  selected: classFilter == null,
                  selectedColor: AppColors.navy,
                  onTap: () => controller.selectClass(null),
                ),
                for (final cls in Get.find<SchoolRepository>().classes)
                  FilterPill(
                    label: cls,
                    selected: classFilter == cls,
                    selectedColor: AppColors.navy,
                    onTap: () => controller.selectClass(cls),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            if (cards.isEmpty)
              EmptyState(
                icon: Icons.event_available_outlined,
                title: 'Sem aulas neste dia',
                message: Get.find<SchoolRepository>().classes.isEmpty
                    ? 'A escola ainda não tem horário. Pode criá-lo ou importá-lo no site da escola.'
                    : null,
              )
            else
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                cards[i],
              ],
          ],
        );
      }),
    );
  }
}
