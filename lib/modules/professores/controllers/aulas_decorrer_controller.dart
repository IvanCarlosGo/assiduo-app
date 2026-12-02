import 'package:get/get.dart';

import '../../../shared/controllers/attendance_controller.dart';
import '../../../shared/data/school_repository.dart';
import '../../../shared/models/attendance_status.dart';
import '../../../shared/models/lesson.dart';
import '../../../shared/models/period.dart';
import '../../../utils/app_clock.dart';

enum AttendanceFilter { all, pending, absent }

class AulasDecorrerController extends GetxController {
  final SchoolRepository _repo = Get.find();
  final AttendanceController _attendance = Get.find();

  final filter = AttendanceFilter.all.obs;

  DateTime get now => AppClock.now();

  /// Tempo a decorrer, se tiver aulas no horário da escola.
  Period? get period {
    final p = _repo.currentClassPeriod(now);
    return (p != null && _repo.lessonsForPeriod(now, p).isNotEmpty) ? p : null;
  }

  List<Lesson> get lessons {
    final p = period;
    return p == null ? const [] : _repo.lessonsForPeriod(now, p);
  }

  AttendanceSummary get summary => _attendance.summarize(lessons);

  /// Aulas filtradas pelo filtro selecionado (reativo).
  List<Lesson> get visibleLessons => switch (filter.value) {
        AttendanceFilter.all => lessons,
        AttendanceFilter.pending => lessons
            .where((l) => _attendance.statusOf(l) == AttendanceStatus.pending)
            .toList(),
        AttendanceFilter.absent => lessons
            .where((l) => _attendance.statusOf(l) == AttendanceStatus.absent)
            .toList(),
      };

  List<Lesson> get weeklyAbsences => _attendance.absencesInWeek(now);

  void setFilter(AttendanceFilter value) => filter.value = value;
}
