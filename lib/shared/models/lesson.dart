import 'period.dart';
import 'teacher.dart';

/// Uma aula de um professor numa turma, num dia e tempo concretos.
///
/// Uma aula do horário que ocupa vários tempos seguidos aparece uma vez em
/// cada tempo, sempre com o mesmo [id]: marcar falta num marca-a em todos.
class Lesson {
  const Lesson({
    required this.id,
    required this.date,
    required this.period,
    required this.teacher,
    required this.className,
    required this.subject,
    required this.room,
    this.horarioId,
  });

  final String id;
  final DateTime date;
  final Period period;
  final Teacher teacher;
  final String className;
  final String subject;
  final String room;

  /// `horario_id` da API (liga a falta à aula), ou `null` na demonstração.
  final int? horarioId;

  @override
  bool operator ==(Object other) => other is Lesson && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
