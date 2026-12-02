import 'package:flutter_test/flutter_test.dart';
import 'package:gestao_escolar_app/shared/controllers/attendance_controller.dart';
import 'package:gestao_escolar_app/shared/data/school_repository.dart';
import 'package:gestao_escolar_app/shared/models/attendance_status.dart';
import 'package:gestao_escolar_app/utils/app_clock.dart';

void main() {
  final repo = SchoolRepository.demo();
  final now = AppClock.now(); // Quinta, 24 set 2026 · 09:10

  test('3.º tempo está a decorrer com 6 aulas por confirmar', () {
    final period = repo.currentClassPeriod(now);
    expect(period?.index, 3);

    final lessons = repo.lessonsForPeriod(now, period!);
    expect(lessons.map((l) => l.teacher.name), [
      'Ana Semedo',
      'Paulo Varela',
      'Carla Monteiro',
      'João Tavares',
      'Rosa Fortes',
      'Nelson Lopes',
    ]);

    final summary = AttendanceController(repo).summarize(lessons);
    expect(summary.pending, 6);
  });

  test('4.º tempo tem 7 aulas e nenhum professor em duas turmas', () {
    final p4 = repo.periods.firstWhere((p) => p.index == 4);
    final lessons = repo.lessonsForPeriod(now, p4);
    expect(lessons.length, 7);
    expect(lessons.map((l) => l.teacher.id).toSet().length, 7);
  });

  test('faltas da semana e marcação de presença', () {
    final ctrl = AttendanceController(repo);
    final absences = ctrl.absencesInWeek(now);
    expect(absences.map((l) => l.teacher.name), ['Paulo Varela', 'Nelson Lopes']);
    expect(absences.first.className, '10ºB');
    expect(ctrl.reasonOf(absences.first), 'Doença');

    final lesson = repo.lessonsForPeriod(now, repo.currentClassPeriod(now)!).first;
    ctrl.markPresent(lesson);
    expect(ctrl.statusOf(lesson), AttendanceStatus.present);
  });
}
