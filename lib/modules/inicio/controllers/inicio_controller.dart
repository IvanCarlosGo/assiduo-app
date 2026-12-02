import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/controllers/attendance_controller.dart';
import '../../../shared/data/school_repository.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/attendance_status.dart';
import '../../../shared/models/lesson.dart';
import '../../../shared/models/period.dart';
import '../../../shared/services/auth_service.dart';
import '../../../utils/app_clock.dart';

class InicioController extends GetxController {
  final SchoolRepository _repo = Get.find();
  final AttendanceController _attendance = Get.find();
  final AuthService _auth = Get.find();

  DateTime get now => AppClock.now();

  AppUser? get user => _auth.user.value;

  /// Tempo a decorrer, se tiver aulas no horário da escola.
  Period? get currentPeriod {
    final p = _repo.currentClassPeriod(now);
    return (p != null && lessonCount(p) > 0) ? p : null;
  }

  /// Próximos tempos de hoje; os tempos letivos sem aulas no horário da
  /// escola (ex: uma manhã que acaba mais cedo) não contam.
  List<Period> get _proximos => _repo
      .upcomingPeriods(now, limit: 99)
      .where((p) => p.isBreak || lessonCount(p) > 0)
      .toList();

  List<Period> get upcomingPeriods {
    final proximos = _proximos;
    // Um intervalo só interessa se ainda houver aulas depois dele
    while (proximos.isNotEmpty && proximos.last.isBreak) {
      proximos.removeLast();
    }
    return proximos.take(2).toList();
  }

  Period? get nextClassPeriod => _proximos.where((p) => !p.isBreak).firstOrNull;

  /// Resumo do tempo atual (reativo: leia dentro de um `Obx`).
  AttendanceSummary get currentSummary {
    final period = currentPeriod;
    if (period == null) return const AttendanceSummary();
    return _attendance.summarize(_repo.lessonsForPeriod(now, period));
  }

  /// Faltas da semana (reativo: leia dentro de um `Obx`).
  List<Lesson> get weeklyAbsences => _attendance.absencesInWeek(now);

  int lessonCount(Period period) =>
      _repo.lessonsForPeriod(now, period).length;

  String reasonOf(Lesson lesson) =>
      _attendance.reasonOf(lesson) ?? 'Sem justificação';

  void confirmPresences() => Get.offNamed(AppRoutes.professores);
}
