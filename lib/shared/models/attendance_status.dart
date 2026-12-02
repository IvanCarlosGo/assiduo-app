import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

enum AttendanceStatus { pending, present, absent }

extension AttendanceStatusStyle on AttendanceStatus {
  String get label => switch (this) {
        AttendanceStatus.pending => 'Por confirmar',
        AttendanceStatus.present => 'Presente',
        AttendanceStatus.absent => 'Falta',
      };

  Color get color => switch (this) {
        AttendanceStatus.pending => AppColors.warning,
        AttendanceStatus.present => AppColors.success,
        AttendanceStatus.absent => AppColors.danger,
      };

  Color get softColor => switch (this) {
        AttendanceStatus.pending => AppColors.warningSoft,
        AttendanceStatus.present => AppColors.successSoft,
        AttendanceStatus.absent => AppColors.dangerSoft,
      };

  IconData get icon => switch (this) {
        AttendanceStatus.pending => Icons.schedule_rounded,
        AttendanceStatus.present => Icons.check_rounded,
        AttendanceStatus.absent => Icons.close_rounded,
      };
}

/// Contagem de estados para um conjunto de aulas.
class AttendanceSummary {
  const AttendanceSummary({
    this.pending = 0,
    this.present = 0,
    this.absent = 0,
  });

  final int pending;
  final int present;
  final int absent;

  int get total => pending + present + absent;
}
