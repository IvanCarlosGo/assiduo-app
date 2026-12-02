import 'package:get/get.dart';

import '../../utils/date_formatter.dart';
import '../models/lesson.dart';
import '../models/period.dart';
import '../models/teacher.dart';
import '../services/api_client.dart';

enum EstadoDados { porCarregar, aCarregar, pronto, erro }

/// Uma linha do horário semanal (`GET /api/horarios`).
class _AulaHorario {
  _AulaHorario.fromJson(Map<String, dynamic> j)
      : id = j['id'] as int,
        dia = j['dia_semana'] as String,
        inicio = _minutos(j['hora_inicio'] as String),
        fim = _minutos(j['hora_fim'] as String),
        sala = (j['sala'] as String?) ?? '',
        professor = Teacher(
          id: '${j['professor_id']}',
          name: j['professor_nome'] as String,
        ),
        disciplina = j['disciplina_nome'] as String,
        turma = j['turma_nome'] as String;

  final int id;
  final String dia;
  final int inicio;
  final int fim;
  final String sala;
  final Teacher professor;
  final String disciplina;
  final String turma;
}

/// "08:15" -> 495 (minutos desde a meia-noite).
int _minutos(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

/// Dados da escola: tempos do dia, horário semanal, turmas e motivos de falta.
///
/// Com servidor ([SchoolRepository.api]) os dados vêm da API e carregam-se
/// com [carregar] depois do login. Em demonstração ([SchoolRepository.demo])
/// gera-se um horário fixo, sem rede.
class SchoolRepository {
  SchoolRepository.api(ApiClient api) : _api = api;

  SchoolRepository.demo() : _api = null {
    _usarDemonstracao();
  }

  final ApiClient? _api;

  bool get isDemo => _api == null;

  final estado = EstadoDados.porCarregar.obs;
  final erro = RxnString();

  List<Period> periods = const [];
  List<String> classes = const [];
  List<String> absenceReasons = const [];

  List<_AulaHorario> _horario = const [];
  final Map<String, List<Lesson>> _cache = {};

  static const _dias = ['segunda', 'terca', 'quarta', 'quinta', 'sexta'];

  /// Lê da API os tempos (os da escola, definidos no site), o horário
  /// semanal e os motivos de falta.
  Future<void> carregar() async {
    final api = _api;
    if (api == null) return;
    estado.value = EstadoDados.aCarregar;
    erro.value = null;
    try {
      final respostas = await Future.wait([
        api.get('/tempos'),
        api.get('/horarios'),
        api.get('/motivos'),
      ]);
      periods = [
        for (final t in respostas[0] as List)
          (t['intervalo'] as bool)
              ? Period.interval(
                  start: _minutos(t['hora_inicio'] as String),
                  end: _minutos(t['hora_fim'] as String))
              : Period(
                  index: t['numero'] as int,
                  start: _minutos(t['hora_inicio'] as String),
                  end: _minutos(t['hora_fim'] as String)),
      ];
      _horario = [
        for (final h in respostas[1] as List)
          _AulaHorario.fromJson(h as Map<String, dynamic>),
      ];
      classes = (_horario.map((a) => a.turma).toSet().toList()..sort());
      absenceReasons = [for (final m in respostas[2] as List) m as String];
      _cache.clear();
      estado.value = EstadoDados.pronto;
    } on ApiException catch (e) {
      erro.value = e.mensagem;
      estado.value = EstadoDados.erro;
    }
  }

  /// Esquece os dados da escola (ao terminar sessão).
  void limpar() {
    if (isDemo) return;
    periods = const [];
    classes = const [];
    absenceReasons = const [];
    _horario = const [];
    _cache.clear();
    erro.value = null;
    estado.value = EstadoDados.porCarregar;
  }

  /// Dias úteis (segunda a sexta) da semana que contém [ref].
  List<DateTime> weekOf(DateTime ref) {
    final d = DateFormatter.dateOnly(ref);
    final monday = d.subtract(Duration(days: d.weekday - 1));
    return List.generate(
      5,
      (i) => DateTime(monday.year, monday.month, monday.day + i),
    );
  }

  List<Lesson> lessonsFor(DateTime day) {
    if (day.weekday > DateTime.friday) return const [];
    final date = DateFormatter.dateOnly(day);
    return _cache.putIfAbsent(
      DateFormatter.key(date),
      () => isDemo ? _generate(date) : _doHorario(date),
    );
  }

  List<Lesson> lessonsForPeriod(DateTime day, Period period) {
    if (period.isBreak) return const [];
    return lessonsFor(day)
        .where((l) => l.period.index == period.index)
        .toList(growable: false);
  }

  /// Id da aula de [horarioId] em [data] (`AAAA-MM-DD`), para ligar as
  /// faltas da API às aulas.
  static String lessonIdFor(String data, int horarioId) =>
      '${data.replaceAll('-', '')}-h$horarioId';

  Lesson? findLesson(DateTime day, String teacherId, String className) {
    for (final l in lessonsFor(day)) {
      if (l.teacher.id == teacherId && l.className == className) return l;
    }
    return null;
  }

  PeriodState stateOf(DateTime day, Period period, DateTime now) {
    if (!now.isBefore(period.endOn(day))) return PeriodState.past;
    if (!now.isBefore(period.startOn(day))) return PeriodState.current;
    return PeriodState.upcoming;
  }

  /// Tempo letivo (não intervalo) a decorrer em [now], se existir.
  Period? currentClassPeriod(DateTime now) {
    if (now.weekday > DateTime.friday) return null;
    for (final p in periods) {
      if (!p.isBreak && stateOf(now, p, now) == PeriodState.current) return p;
    }
    return null;
  }

  /// Próximos tempos (incluindo intervalos) que ainda não começaram hoje.
  List<Period> upcomingPeriods(DateTime now, {int limit = 2}) {
    if (now.weekday > DateTime.friday) return const [];
    return periods
        .where((p) => stateOf(now, p, now) == PeriodState.upcoming)
        .take(limit)
        .toList(growable: false);
  }

  /// Aulas do horário semanal nesse dia; uma aula que ocupa vários tempos
  /// aparece em cada um deles (com o mesmo id).
  List<Lesson> _doHorario(DateTime date) {
    final dia = _dias[date.weekday - 1];
    final data = '${date.year}-${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
    final lessons = <Lesson>[
      for (final aula in _horario.where((a) => a.dia == dia))
        for (final p in periods.where((p) =>
            !p.isBreak && aula.inicio <= p.start && aula.fim >= p.end))
          Lesson(
            id: lessonIdFor(data, aula.id),
            date: date,
            period: p,
            teacher: aula.professor,
            className: aula.turma,
            subject: aula.disciplina,
            room: aula.sala,
            horarioId: aula.id,
          ),
    ];
    lessons.sort((a, b) {
      final porTempo = a.period.start.compareTo(b.period.start);
      return porTempo != 0
          ? porTempo
          : a.teacher.name.compareTo(b.teacher.name);
    });
    return lessons;
  }

  // ---------------------------------------------------------------------
  // Demonstração
  // ---------------------------------------------------------------------

  /// A ordem importa: a rotação do horário usa o índice de cada professor.
  static const _demoTeachers = [
    Teacher(id: 'sp', name: 'Sónia Pires', subject: 'Biologia', room: 'Lab. 1'),
    Teacher(id: 'rf', name: 'Rosa Fortes', subject: 'Português', room: 'Sala 10'),
    Teacher(id: 'rg', name: 'Rui Gomes', subject: 'Educação Física', room: 'Pavilhão'),
    Teacher(id: 'nl', name: 'Nelson Lopes', subject: 'História', room: 'Sala 14'),
    Teacher(id: 'hd', name: 'Helena Duarte', subject: 'Química', room: 'Lab. 3'),
    Teacher(id: 'as', name: 'Ana Semedo', subject: 'Inglês', room: 'Sala 11'),
    Teacher(id: 'ms', name: 'Marco Silva', subject: 'Filosofia', room: 'Sala 05'),
    Teacher(id: 'pv', name: 'Paulo Varela', subject: 'Física', room: 'Sala 08'),
    Teacher(id: 'lb', name: 'Lúcia Brito', subject: 'Geografia', room: 'Sala 07'),
    Teacher(id: 'cm', name: 'Carla Monteiro', subject: 'Informática', room: 'Lab. 2'),
    Teacher(id: 'tr', name: 'Tiago Ramos', subject: 'Economia', room: 'Sala 09'),
    Teacher(id: 'jt', name: 'João Tavares', subject: 'Matemática', room: 'Sala 12'),
  ];

  void _usarDemonstracao() {
    // Horário fixo da demonstração (com servidor, os tempos vêm da escola: /api/tempos)
    periods = const [
      Period(index: 1, start: 450, end: 495), // 07:30 – 08:15
      Period(index: 2, start: 495, end: 540), // 08:15 – 09:00
      Period(index: 3, start: 540, end: 585), // 09:00 – 09:45
      Period.interval(start: 585, end: 600), // 09:45 – 10:00
      Period(index: 4, start: 600, end: 645), // 10:00 – 10:45
      Period(index: 5, start: 645, end: 690), // 10:45 – 11:30
      Period(index: 6, start: 690, end: 735), // 11:30 – 12:15
    ];
    classes = const ['10ºA', '10ºB', '11ºA', '11ºB', '12ºA', '12ºB'];
    absenceReasons = const [
      'Doença',
      'Sem justificação',
      'Motivo pessoal',
      'Formação',
      'Serviço oficial',
    ];
    estado.value = EstadoDados.pronto;
  }

  /// Gera um horário determinístico: em cada tempo, cada turma tem um
  /// professor diferente (rotação sem conflitos).
  List<Lesson> _generate(DateTime date) {
    final key = DateFormatter.key(date);
    final w = date.weekday - 1;
    const teachers = _demoTeachers;
    final n = teachers.length;
    final lessons = <Lesson>[];

    Lesson aula(String id, Period p, Teacher t, String cls) => Lesson(
          id: id,
          date: date,
          period: p,
          teacher: t,
          className: cls,
          subject: t.subject,
          room: t.room,
        );

    for (final p in periods.where((p) => !p.isBreak)) {
      final pi = p.index - 1;
      for (var c = 0; c < classes.length; c++) {
        lessons.add(aula('$key-${p.index}-$c', p,
            teachers[(c * 2 + pi + w) % n], classes[c]));
      }
      // O 4.º tempo tem desdobramento do 11ºA (turno 2).
      if (p.index == 4) {
        lessons.add(aula(
            '$key-${p.index}-t2', p, teachers[(pi + w + 1) % n], '11ºA'));
      }
    }
    return lessons;
  }
}
