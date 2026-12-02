import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../shared/models/attendance_status.dart';
import '../../../shared/models/period.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/badges.dart';
import '../../../shared/widgets/page_layout.dart';
import '../../../utils/date_formatter.dart';

/// Cartão com o tempo atual, progresso e contadores.
class PeriodSummaryCard extends StatelessWidget {
  const PeriodSummaryCard({
    super.key,
    required this.period,
    required this.now,
    required this.summary,
  });

  final Period period;
  final DateTime now;
  final AttendanceSummary summary;

  @override
  Widget build(BuildContext context) {
    final remaining = period.endOn(now).difference(now).inMinutes;
    final elapsed = now.difference(period.startOn(now)).inMinutes;

    return AppCard(
      radius: 24,
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 16,
            runSpacing: 10,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusBadge(
                label: 'Agora · ${period.label}',
                background: AppColors.primarySoft,
                foreground: AppColors.primary,
                fontSize: 16,
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${DateFormatter.minutes(period.start)} – '
                          '${DateFormatter.minutes(period.end)} ',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    TextSpan(
                      text: ' faltam $remaining min',
                      style: const TextStyle(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          RoundedProgressBar(value: elapsed / period.durationMinutes),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _StatTile(
                  value: summary.pending,
                  label: 'Por confirmar',
                  status: AttendanceStatus.pending,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  value: summary.present,
                  label: 'Presentes',
                  status: AttendanceStatus.present,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatTile(
                  value: summary.absent,
                  label: 'Faltas',
                  status: AttendanceStatus.absent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.value,
    required this.label,
    required this.status,
  });

  final int value;
  final String label;
  final AttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 20, 12, 20),
      decoration: BoxDecoration(
        color: status.softColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: status.color,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: status.color, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
