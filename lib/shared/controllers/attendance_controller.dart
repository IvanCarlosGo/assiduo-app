import 'dart:async';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/api_config.dart';
import '../../utils/app_clock.dart';
import '../data/school_repository.dart';
import '../models/attendance_status.dart';
import '../models/lesson.dart';
import '../services/api_client.dart';

/// Registo anterior de uma aula — usado para "Desfazer".
typedef AttendanceSnapshot = ({AttendanceStatus status, String? reason});

/// Estado global (reativo) das presenças/faltas dos professores.
///
/// Registado como permanente no [InitialBinding]; qualquer `Obx` que leia
/// estes dados é reconstruído automaticamente quando mudam.
///
/// Com servidor:
/// * as **faltas** vêm de `GET /api/faltas` e gravam-se com `POST` /
///   `DELETE /api/faltas` — ficam visíveis no site da escola;
/// * as **presenças confirmadas** são só um apoio de quem faz a ronda (a API
///   não as regista): ficam guardadas neste telemóvel, durante a semana.
///
/// As ações devolvem `null` quando correm bem, ou a mensagem de erro; nesse
/// caso o estado anterior é reposto.
class AttendanceController extends GetxController {
  AttendanceController(this._repo, {ApiClient? api, SharedPreferences? prefs})
      : _api = api,
        _prefs = prefs {
    if (_api == null) _seed();
  }

  static AttendanceController get to => Get.find();

  static const _chavePresencas = 'presencas_confirmadas';

  final SchoolRepository _repo;
  final ApiClient? _api;
  final SharedPreferences? _prefs;

  final _status = <String, AttendanceStatus>{}.obs;
  final _reasons = <String, String>{}.obs;

  /// Aula -> id da falta no servidor (para a poder anular).
  final _faltaIds = <String, int>{};

  /// Semana (segunda-feira, `AAAA-MM-DD`) cujas faltas estão carregadas.
  String? _semana;
  Timer? _timer;

  AttendanceStatus statusOf(Lesson lesson) =>
      _status[lesson.id] ?? AttendanceStatus.pending;

  String? reasonOf(Lesson lesson) => _reasons[lesson.id];

  AttendanceSnapshot snapshot(Lesson lesson) =>
      (status: statusOf(lesson), reason: reasonOf(lesson));

  // ---------------------------------------------------------------------
  // Carregamento
  // ---------------------------------------------------------------------

  /// Depois do login: horário da escola e faltas da semana.
  Future<void> carregarDados() async {
    if (_api == null) return;
    await _repo.carregar();
    if (_repo.estado.value != EstadoDados.pronto) return;
    try {
      await _carregarSemana(AppClock.now());
    } on ApiException catch (e) {
      _repo.erro.value = e.mensagem;
      _repo.estado.value = EstadoDados.erro;
      return;
    }
    _timer?.cancel();
    _timer = Timer.periodic(ApiConfig.atualizarFaltas, (_) => _atualizarEmSilencio());
  }

  /// "Puxar para atualizar": volta a ler o horário e as faltas.
  Future<void> atualizar() => carregarDados();

  /// Ao terminar sessão.
  void limpar() {
    if (_api == null) return;
    _timer?.cancel();
    _timer = null;
    _semana = null;
    _status.clear();
    _reasons.clear();
    _faltaIds.clear();
    _repo.limpar();
  }

  @override
  void onClose() {
    _timer?.cancel();
    super.onClose();
  }

  Future<void> _atualizarEmSilencio() async {
    try {
      await _carregarSemana(AppClock.now());
    } on ApiException {
      // Sem rede: fica com o que já tem e tenta na próxima vez.
    }
  }

  Future<void> _carregarSemana(DateTime ref) async {
    final dias = _repo.weekOf(ref);
    final de = _data(dias.first);
    final faltas = await _api!.get('/faltas', query: {
      'de': de,
      'ate': _data(dias.last),
    }) as List;

    final status = <String, AttendanceStatus>{};
    final motivos = <String, String>{};
    _faltaIds.clear();

    // Presenças confirmadas neste telemóvel (só as desta semana)
    final idsSemana = {for (final d in dias) ..._repo.lessonsFor(d).map((l) => l.id)};
    final presencas = (_prefs?.getStringList(_chavePresencas) ?? const <String>[])
        .where(idsSemana.contains);
    for (final id in presencas) {
      status[id] = AttendanceStatus.present;
    }

    for (final f in faltas) {
      final horarioId = f['horario_id'] as int?;
      if (horarioId == null) continue; // falta sem aula do horário: só no site
      final id = SchoolRepository.lessonIdFor(f['data_falta'] as String, horarioId);
      status[id] = AttendanceStatus.absent;
      final motivo = f['motivo'] as String?;
      if (motivo != null) motivos[id] = motivo;
      _faltaIds[id] = f['id'] as int;
    }

    _semana = de;
    _status
      ..clear()
      ..addAll(status);
    _reasons
      ..clear()
      ..addAll(motivos);
    _guardarPresencas();
  }

  // ---------------------------------------------------------------------
  // Ações
  // ---------------------------------------------------------------------

  Future<String?> markPresent(Lesson lesson) async {
    final antes = snapshot(lesson);
    // Tinha falta registada: anula-a primeiro no servidor
    if (antes.status == AttendanceStatus.absent) {
      final erro = await _anularFalta(lesson);
      if (erro != null) return erro;
    }
    _reasons.remove(lesson.id);
    _status[lesson.id] = AttendanceStatus.present;
    _guardarPresencas();
    return null;
  }

  /// Regista a falta. O motivo é opcional: na app não se pede (só no site).
  Future<String?> markAbsent(Lesson lesson, [String? reason]) async {
    final antes = snapshot(lesson);
    // Atualização otimista: o ecrã muda logo; se o servidor falhar, repõe-se
    if (reason == null) {
      _reasons.remove(lesson.id);
    } else {
      _reasons[lesson.id] = reason;
    }
    _status[lesson.id] = AttendanceStatus.absent;
    _guardarPresencas();

    final api = _api;
    if (api == null) return null;
    final professorId = lesson.teacher.apiId;
    if (professorId == null) return null;

    try {
      // Já tinha falta (mudança de motivo): a API não edita, anula e regista de novo
      if (antes.status == AttendanceStatus.absent && _faltaIds.containsKey(lesson.id)) {
        await _apagar(_faltaIds[lesson.id]!);
        _faltaIds.remove(lesson.id);
      }
      final falta = await api.post('/faltas', {
        'professor_id': professorId,
        'horario_id': ?lesson.horarioId,
        'data_falta': _data(lesson.date),
        'motivo': ?reason,
      }) as Map<String, dynamic>;
      _faltaIds[lesson.id] = falta['id'] as int;
      return null;
    } on ApiException catch (e) {
      // Pedido repetido (ex: rede falhou depois de gravar): a falta já existe
      if (e.status == 409 && e.dados?['falta_id'] is int) {
        _faltaIds[lesson.id] = e.dados!['falta_id'] as int;
        return null;
      }
      _repor(lesson, antes);
      return e.mensagem;
    }
  }

  Future<String?> clear(Lesson lesson) async {
    if (statusOf(lesson) == AttendanceStatus.absent) {
      final erro = await _anularFalta(lesson);
      if (erro != null) return erro;
    }
    _reasons.remove(lesson.id);
    _status.remove(lesson.id);
    _guardarPresencas();
    return null;
  }

  /// Repõe um registo anterior ("Desfazer").
  Future<String?> restore(Lesson lesson, AttendanceSnapshot snap) {
    return switch (snap.status) {
      AttendanceStatus.pending => clear(lesson),
      AttendanceStatus.present => markPresent(lesson),
      AttendanceStatus.absent =>
        markAbsent(lesson, snap.reason),
    };
  }

  Future<String?> _anularFalta(Lesson lesson) async {
    final id = _faltaIds[lesson.id];
    if (_api == null || id == null) return null;
    try {
      await _apagar(id);
      _faltaIds.remove(lesson.id);
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    }
  }

  Future<void> _apagar(int faltaId) async {
    try {
      await _api!.delete('/faltas/$faltaId');
    } on ApiException catch (e) {
      if (e.status != 404) rethrow; // já tinha sido apagada (ex: no site)
    }
  }

  void _repor(Lesson lesson, AttendanceSnapshot snap) {
    switch (snap.status) {
      case AttendanceStatus.pending:
        _status.remove(lesson.id);
        _reasons.remove(lesson.id);
      case AttendanceStatus.present:
        _status[lesson.id] = AttendanceStatus.present;
        _reasons.remove(lesson.id);
      case AttendanceStatus.absent:
        _status[lesson.id] = AttendanceStatus.absent;
        final reason = snap.reason;
        if (reason == null) {
          _reasons.remove(lesson.id);
        } else {
          _reasons[lesson.id] = reason;
        }
    }
    _guardarPresencas();
  }

  void _guardarPresencas() {
    final prefs = _prefs;
    if (prefs == null || _api == null) return;
    prefs.setStringList(_chavePresencas, [
      for (final e in _status.entries)
        if (e.value == AttendanceStatus.present) e.key,
    ]);
  }

  static String _data(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  // ---------------------------------------------------------------------
  // Leitura
  // ---------------------------------------------------------------------

  AttendanceSummary summarize(Iterable<Lesson> lessons) {
    var pending = 0, present = 0, absent = 0;
    for (final l in lessons) {
      switch (statusOf(l)) {
        case AttendanceStatus.pending:
          pending++;
        case AttendanceStatus.present:
          present++;
        case AttendanceStatus.absent:
          absent++;
      }
    }
    return AttendanceSummary(pending: pending, present: present, absent: absent);
  }

  /// Aulas com falta na semana de [ref], da mais recente para a mais antiga.
  /// (Uma aula de vários tempos conta uma vez.)
  List<Lesson> absencesInWeek(DateTime ref) {
    // Mudou de semana (ex: segunda de manhã): lê as faltas da nova semana
    if (_api != null && _semana != null && _semana != _data(_repo.weekOf(ref).first)) {
      _semana = _data(_repo.weekOf(ref).first);
      Future.microtask(_atualizarEmSilencio); // fora do build

    }
    final vistos = <String>{};
    final result = [
      for (final day in _repo.weekOf(ref))
        ..._repo.lessonsFor(day).where(
            (l) => statusOf(l) == AttendanceStatus.absent && vistos.add(l.id)),
    ];
    result.sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.period.index.compareTo(a.period.index);
    });
    return result;
  }

  /// Dados de demonstração: aulas já terminadas ficam confirmadas, com
  /// duas faltas registadas no início da semana.
  void _seed() {
    final now = AppClock.now();
    final week = _repo.weekOf(now);
    final seeded = <String, AttendanceStatus>{};
    final reasons = <String, String>{};

    for (final day in week) {
      for (final lesson in _repo.lessonsFor(day)) {
        if (!now.isBefore(lesson.period.endOn(day))) {
          seeded[lesson.id] = AttendanceStatus.present;
        }
      }
    }

    void absence(int dayIndex, String teacherId, String cls, String reason) {
      final lesson = _repo.findLesson(week[dayIndex], teacherId, cls);
      if (lesson == null || now.isBefore(lesson.period.endOn(lesson.date))) {
        return;
      }
      seeded[lesson.id] = AttendanceStatus.absent;
      reasons[lesson.id] = reason;
    }

    absence(0, 'nl', '12ºB', 'Sem justificação'); // segunda
    absence(1, 'pv', '10ºB', 'Doença'); // terça

    _status.addAll(seeded);
    _reasons.addAll(reasons);
  }
}
