import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../shared/models/period.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../utils/date_formatter.dart';

class UpcomingPeriodsCard extends StatelessWidget {
  const UpcomingPeriodsCard({
    super.key,
    required this.periods,
    required this.lessonCount,
  });

  final List<Period> periods;
  final int Function(Period period) lessonCount;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Próximos tempos',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          if (periods.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Não há mais tempos hoje.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
            ),
          for (var i = 0; i < periods.length; i++) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Row(
                children: [
                  Text(
                    '${DateFormatter.minutes(periods[i].start)} – '
                    '${DateFormatter.minutes(periods[i].end)}',
                    style: const TextStyle(
                      fontSize: 17,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      periods[i].isBreak
                          ? periods[i].label
                          : '${periods[i].label} · '
                              '${lessonCount(periods[i])} aulas',
                      textAlign: TextAlign.right,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
