import 'package:flutter/material.dart';

import '../../../config/app_colors.dart';
import '../../../shared/models/attendance_status.dart';
import '../../../shared/models/period.dart';
import '../../../utils/date_formatter.dart';

/// Cartão azul "A decorrer agora".
class CurrentPeriodCard extends StatelessWidget {
  const CurrentPeriodCard({
    super.key,
    required this.period,
    required this.now,
    required this.summary,
    required this.onConfirm,
  });

  final Period period;
  final DateTime now;
  final AttendanceSummary summary;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final remaining = period.endOn(now).difference(now).inMinutes;
    final elapsed = now.difference(period.startOn(now)).inMinutes;
    final progress = elapsed / period.durationMinutes;
    final status = summary.pending > 0
        ? '${summary.pending} por confirmar'
        : 'presenças confirmadas';

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.primaryDeep.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'A decorrer agora',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Spacer(),
              Text(
                'faltam $remaining min',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Text(
            '${period.label} · ${DateFormatter.minutes(period.start)} – '
            '${DateFormatter.minutes(period.end)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${summary.total} professores em aula · $status',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.9),
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 22),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 10,
              color: Colors.white,
              backgroundColor: AppColors.primaryDeep.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 60,
            child: FilledButton(
              onPressed: onConfirm,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      'Confirmar presenças',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 18),
                    ),
                  ),
                  SizedBox(width: 10),
                  Icon(Icons.arrow_forward_rounded),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mostrado quando não há nenhum tempo letivo a decorrer.
class NoCurrentPeriodCard extends StatelessWidget {
  const NoCurrentPeriodCard({super.key, this.next});

  final Period? next;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Sem aulas a decorrer',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            next == null
                ? 'Não há mais tempos letivos hoje.'
                : 'Próximo: ${next!.label} às ${DateFormatter.minutes(next!.start)}',
            style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9), fontSize: 17),
          ),
        ],
      ),
    );
  }
}
