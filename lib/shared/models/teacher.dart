class Teacher {
  const Teacher({
    required this.id,
    required this.name,
    this.subject = '',
    this.room = '',
  });

  /// Na API é o `professor_id` (em texto); nos dados de demonstração, um código.
  final String id;
  final String name;

  /// Disciplina e sala habituais (só nos dados de demonstração; com a API
  /// vêm de cada aula — ver `Lesson.subject` e `Lesson.room`).
  final String subject;
  final String room;

  /// `professor_id` numérico da API, ou `null` nos dados de demonstração.
  int? get apiId => int.tryParse(id);

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}
