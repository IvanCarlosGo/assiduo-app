import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:gestao_escolar_app/config/app_colors.dart';
import 'package:gestao_escolar_app/config/marca.dart';
import 'package:gestao_escolar_app/shared/controllers/attendance_controller.dart';
import 'package:gestao_escolar_app/shared/data/school_repository.dart';
import 'package:gestao_escolar_app/shared/models/attendance_status.dart';
import 'package:gestao_escolar_app/shared/services/api_client.dart';
import 'package:gestao_escolar_app/shared/services/auth_service.dart';
import 'package:gestao_escolar_app/utils/app_clock.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Servidor falso com as respostas documentadas em docs/API.md.
class _ServidorFalso {
  final pedidos = <http.Request>[];
  final faltas = <Map<String, dynamic>>[
    {
      'id': 7, 'professor_id': 2, 'professor_nome': 'Bruno Lima', 'horario_id': 11,
      'data_falta': '2026-11-10', 'hora_inicio': '07:30', 'hora_fim': '08:15',
      'tipo': 'falta', 'motivo': 'Formação', 'justificada': false,
    },
  ];
  var proximoId = 100;

  /// Respostas configuráveis por teste
  List<Map<String, dynamic>> tempos = [
    {'numero': 1, 'hora_inicio': '07:30', 'hora_fim': '08:15', 'intervalo': false},
    {'numero': 2, 'hora_inicio': '08:15', 'hora_fim': '09:00', 'intervalo': false},
    {'numero': 3, 'hora_inicio': '09:00', 'hora_fim': '09:45', 'intervalo': false},
    {'numero': null, 'hora_inicio': '09:45', 'hora_fim': '10:30', 'intervalo': true},
  ];
  List<Map<String, dynamic>>? horarios;
  int? erroNoPost;
  bool postRepetido = false;

  static const utilizador = {
    'id': 3, 'nome': 'Maria Lopes', 'email': 'sec@escola.cv', 'perfil': 'secretaria',
    'perfil_nome': 'Secretaria',
    'escola': {'id': 1, 'nome': 'Escola Secundária Exemplo', 'sigla': 'ESE',
               'logo': '/img/escolas/1.png', 'cor': '#1E3A8A'},
  };

  late final cliente = MockClient((pedido) async {
    pedidos.add(pedido);
    final caminho = pedido.url.path;
    http.Response json(Object? corpo, [int status = 200]) => http.Response.bytes(
        utf8.encode(jsonEncode(corpo)), status,
        headers: {'content-type': 'application/json; charset=utf-8'});

    if (caminho == '/api/login') {
      final corpo = jsonDecode(pedido.body) as Map<String, dynamic>;
      if (corpo['palavra_passe'] != 'certa') {
        return json({'erro': 'Email ou palavra-passe incorretos.'}, 401);
      }
      return json({'token': 'tok-123', 'expira_em': '2026-12-12T00:00:00Z', 'utilizador': utilizador});
    }
    if (pedido.headers['Authorization'] != 'Bearer tok-123') {
      return json({'erro': 'Token em falta, inválido ou expirado.'}, 401);
    }
    switch ((pedido.method, caminho)) {
      case ('GET', '/api/eu'):
        return json(utilizador);
      case ('GET', '/api/tempos'):
        return json(tempos);
      case ('GET', '/api/horarios') when horarios != null:
        return json(horarios);
      case ('GET', '/api/horarios'):
        return json([
          // Aula de dois tempos (08:15–09:45) na quinta
          {'id': 85, 'dia_semana': 'quinta', 'hora_inicio': '08:15', 'hora_fim': '09:45',
           'sala': 'Sala 20', 'professor_id': 1, 'professor_nome': 'Ana Sofia Martins',
           'disciplina_id': 1, 'disciplina_nome': 'Matemática', 'turma_id': 1, 'turma_nome': '10ºA'},
          {'id': 86, 'dia_semana': 'quinta', 'hora_inicio': '08:15', 'hora_fim': '09:00',
           'sala': 'Lab. 1', 'professor_id': 2, 'professor_nome': 'Bruno Lima',
           'disciplina_id': 2, 'disciplina_nome': 'Biologia', 'turma_id': 2, 'turma_nome': '11ºB'},
          {'id': 11, 'dia_semana': 'terca', 'hora_inicio': '07:30', 'hora_fim': '08:15',
           'sala': 'Lab. 1', 'professor_id': 2, 'professor_nome': 'Bruno Lima',
           'disciplina_id': 2, 'disciplina_nome': 'Biologia', 'turma_id': 2, 'turma_nome': '11ºB'},
        ]);
      case ('GET', '/api/motivos'):
        return json(['Doença', 'Formação', 'Outro']);
      case ('GET', '/api/faltas'):
        final de = pedido.url.queryParameters['de']!;
        final ate = pedido.url.queryParameters['ate']!;
        return json([
          for (final f in faltas)
            if ((f['data_falta'] as String).compareTo(de) >= 0 &&
                (f['data_falta'] as String).compareTo(ate) <= 0)
              f,
        ]);
      case ('POST', '/api/faltas'):
        if (erroNoPost != null) return json({'erro': 'Erro interno do servidor.'}, erroNoPost!);
        final corpo = jsonDecode(pedido.body) as Map<String, dynamic>;
        if (postRepetido) {
          final id = proximoId++;
          faltas.add({...corpo, 'id': id});
          return json({'erro': 'Esta falta já está registada.', 'falta_id': id}, 409);
        }
        final falta = {...corpo, 'id': proximoId++, 'tipo': 'falta', 'justificada': false};
        faltas.add(falta);
        return json(falta, 201);
    }
    if (pedido.method == 'DELETE' && caminho.startsWith('/api/faltas/')) {
      final id = int.parse(caminho.split('/').last);
      final antes = faltas.length;
      faltas.removeWhere((f) => f['id'] == id);
      return antes == faltas.length
          ? json({'erro': 'Falta não encontrada.'}, 404)
          : http.Response('', 204);
    }
    return json({'erro': 'Endpoint não encontrado.'}, 404);
  });
}

void main() {
  late _ServidorFalso servidor;
  late ApiClient api;
  late SchoolRepository repo;
  late AttendanceController presencas;
  late SharedPreferences prefs;

  final quinta = DateTime(2026, 11, 12);

  setUp(() async {
    Get.testMode = true;
    AppClock.setFixed(DateTime(2026, 11, 12, 8, 30)); // quinta, 2.º tempo
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    servidor = _ServidorFalso();
    api = ApiClient(cliente: servidor.cliente, baseUrl: 'http://servidor');
    repo = SchoolRepository.api(api);
    presencas = AttendanceController(repo, api: api, prefs: prefs);
    Get.put(presencas, permanent: true);
  });

  tearDown(() {
    presencas.limpar();
    Get.reset();
    AppColors.aplicarCor(null);
  });

  Future<void> entrar() async {
    final auth = AuthService(api: api, prefs: prefs);
    Get.put(auth, permanent: true);
    expect(await auth.login('sec@escola.cv', 'certa'), isNull);
    await presencas.carregarDados();
  }

  test('login: guarda o token e veste a identidade da escola', () async {
    final auth = AuthService(api: api, prefs: prefs);
    expect(await auth.login('sec@escola.cv', 'errada'), 'Email ou palavra-passe incorretos.');
    expect(auth.isLoggedIn, isFalse);

    expect(await auth.login('sec@escola.cv', 'certa'), isNull);
    expect(auth.user.value!.name, 'Maria Lopes');
    expect(auth.user.value!.role, 'Secretaria');
    expect(auth.user.value!.escola.logoUrl, 'http://servidor/img/escolas/1.png');
    expect(AppColors.primary, const Color(0xFF1E3A8A));

    // Ao reabrir a app, a sessão é retomada sem novo login
    final novaApi = ApiClient(cliente: servidor.cliente, baseUrl: 'http://servidor');
    final retomada = AuthService(api: novaApi, prefs: prefs);
    await retomada.restaurarSessao();
    expect(retomada.user.value?.email, 'sec@escola.cv');
    expect(novaApi.token, 'tok-123');

    await retomada.logout();
    expect(AppColors.primary, Marca.azul);
    expect(prefs.getString('sessao_token'), isNull);
  });

  test('horário da API: aula de dois tempos aparece nos dois, com o mesmo id', () async {
    await entrar();
    expect(repo.estado.value, EstadoDados.pronto);
    expect(repo.periods.where((p) => p.isBreak).length, 1);
    expect(repo.classes, ['10ºA', '11ºB']);
    expect(repo.absenceReasons, ['Doença', 'Formação', 'Outro']);

    final p2 = repo.periods.firstWhere((p) => p.index == 2);
    final p3 = repo.periods.firstWhere((p) => p.index == 3);
    expect(repo.currentClassPeriod(AppClock.now()), p2);
    expect(repo.lessonsForPeriod(quinta, p2).map((l) => l.teacher.name),
        ['Ana Sofia Martins', 'Bruno Lima']);
    final noTerceiro = repo.lessonsForPeriod(quinta, p3).single;
    expect(noTerceiro.id, repo.lessonsForPeriod(quinta, p2).first.id);
    expect(noTerceiro.subject, 'Matemática');
    expect(noTerceiro.room, 'Sala 20');
  });

  test('aula de 2 tempos com mudança de sala entre eles (Horário geral) aparece nos dois', () async {
    servidor.tempos = [
      {'numero': 1, 'hora_inicio': '08:00', 'hora_fim': '08:50', 'intervalo': false},
      {'numero': 2, 'hora_inicio': '09:00', 'hora_fim': '09:50', 'intervalo': false},
      {'numero': 3, 'hora_inicio': '10:00', 'hora_fim': '10:50', 'intervalo': false},
    ];
    servidor.horarios = [
      {'id': 90, 'dia_semana': 'quinta', 'hora_inicio': '08:00', 'hora_fim': '09:50',
       'sala': 'Sala 1', 'professor_id': 1, 'professor_nome': 'Ana Sofia Martins',
       'disciplina_id': 1, 'disciplina_nome': 'Matemática', 'turma_id': 1, 'turma_nome': '10ºA'},
    ];
    await entrar();
    final [p1, p2, p3] = repo.periods;
    final noPrimeiro = repo.lessonsForPeriod(quinta, p1).single;
    final noSegundo = repo.lessonsForPeriod(quinta, p2).single;
    expect(noSegundo.id, noPrimeiro.id);
    expect(repo.lessonsForPeriod(quinta, p3), isEmpty);

    // Às 09:10 (2.º tempo) a aula está a decorrer; uma falta conta uma vez na semana
    AppClock.setFixed(DateTime(2026, 11, 12, 9, 10));
    expect(repo.currentClassPeriod(AppClock.now()), p2);
    expect(await presencas.markAbsent(noSegundo, 'Doença'), isNull);
    expect(presencas.statusOf(noPrimeiro), AttendanceStatus.absent);
    expect(presencas.absencesInWeek(quinta).where((l) => l.id == noPrimeiro.id).length, 1);
  });

  test('faltas da semana vêm do servidor', () async {
    await entrar();
    final faltas = presencas.absencesInWeek(quinta);
    expect(faltas.single.teacher.name, 'Bruno Lima');
    expect(presencas.reasonOf(faltas.single), 'Formação');
  });

  test('marcar falta grava no servidor e "repor" anula-a', () async {
    await entrar();
    final p2 = repo.periods.firstWhere((p) => p.index == 2);
    final aula = repo.lessonsForPeriod(quinta, p2).first;

    expect(await presencas.markAbsent(aula, 'Doença'), isNull);
    final post = servidor.pedidos.lastWhere((p) => p.method == 'POST');
    expect(jsonDecode(post.body), {
      'professor_id': 1, 'horario_id': 85, 'data_falta': '2026-11-12', 'motivo': 'Doença',
    });
    expect(presencas.statusOf(aula), AttendanceStatus.absent);
    expect(servidor.faltas.length, 2);

    expect(await presencas.clear(aula), isNull);
    expect(servidor.pedidos.last.method, 'DELETE');
    expect(servidor.faltas.length, 1);
    expect(presencas.statusOf(aula), AttendanceStatus.pending);
  });

  test('pedido repetido (409) conta como gravado', () async {
    await entrar();
    final aula = repo.lessonsForPeriod(quinta, repo.periods[1]).first;
    servidor.postRepetido = true;
    expect(await presencas.markAbsent(aula, 'Doença'), isNull);
    expect(presencas.statusOf(aula), AttendanceStatus.absent);
    // E pode ser anulada com o id que o 409 indicou
    expect(await presencas.markPresent(aula), isNull);
    expect(servidor.faltas.length, 1);
  });

  test('erro do servidor repõe o estado anterior e devolve a mensagem', () async {
    await entrar();
    final aula = repo.lessonsForPeriod(quinta, repo.periods[1]).first;
    await presencas.markPresent(aula);
    servidor.erroNoPost = 500;
    expect(await presencas.markAbsent(aula, 'Doença'), 'Erro interno do servidor.');
    expect(presencas.statusOf(aula), AttendanceStatus.present);
  });

  test('presenças confirmadas ficam guardadas no telemóvel', () async {
    await entrar();
    final aula = repo.lessonsForPeriod(quinta, repo.periods[1]).last;
    await presencas.markPresent(aula);
    expect(prefs.getStringList('presencas_confirmadas'), [aula.id]);

    final outro = AttendanceController(repo, api: api, prefs: prefs);
    await outro.carregarDados();
    expect(outro.statusOf(aula), AttendanceStatus.present);
    outro.limpar();
  });

  test('401 fora do login avisa que a sessão terminou', () async {
    var avisos = 0;
    api.onNaoAutorizado = () => avisos++;
    await expectLater(api.get('/eu'), throwsA(isA<ApiException>()));
    expect(avisos, 1);
    await expectLater(api.post('/login', {'email': 'x', 'palavra_passe': 'y'}),
        throwsA(isA<ApiException>()));
    expect(avisos, 1);
  });

  test('sem rede: mensagem clara', () async {
    final semRede = ApiClient(
      cliente: MockClient((_) => throw const SocketExceptionFalsa()),
      baseUrl: 'http://servidor',
    );
    await expectLater(
      semRede.get('/tempos'),
      throwsA(isA<ApiException>().having((e) => e.semLigacao, 'semLigacao', isTrue)),
    );
  });
}

class SocketExceptionFalsa implements Exception {
  const SocketExceptionFalsa();
}
