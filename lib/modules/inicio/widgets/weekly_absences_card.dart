import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../shared/models/lesson.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/initials_avatar.dart';
import '../../../utils/date_formatter.dart';

class WeeklyAbsencesCard extends StatelessWidget {
  const WeeklyAbsencesCard({
    super.key,
    required this.absences,
    required this.reasons,
  });

  final List<Lesson> absences;

  /// Motivo de cada falta (mesma ordem de [absences]).
  final List<String> reasons;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Expanded(
                child: Text(
                  'Faltas de professores',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                'esta semana',
                style: TextStyle(fontSize: 16, color: AppColors.textSecondary),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (absences.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Sem faltas registadas esta semana.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
              ),
            ),
          for (var i = 0; i < absences.length; i++) ...[
            if (i > 0) const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                children: [
                  InitialsAvatar.danger(
                    initials: absences[i].teacher.initials,
                    size: 56,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          absences[i].teacher.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${absences[i].subject} · ${absences[i].className} · '
                          '${reasons[i]}',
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
                    DateFormatter.dayMonth(absences[i].date),
                    style: const TextStyle(
                      fontSize: 16,
                      color: AppColors.textSecondary,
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
