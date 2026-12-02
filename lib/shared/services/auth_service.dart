import 'dart:convert';

import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_colors.dart';
import '../../routes/app_routes.dart';
import '../controllers/attendance_controller.dart';
import '../models/app_user.dart';
import '../models/escola.dart';
import '../widgets/app_snackbar.dart';
import 'api_client.dart';

/// Sessão do utilizador.
///
/// Com servidor: `POST /api/login` devolve o token (válido 30 dias) e o
/// utilizador; ambos ficam guardados no telemóvel, para não ter de entrar
/// sempre que abre a app. Sem [api] funciona em modo demonstração.
class AuthService extends GetxService {
  AuthService({ApiClient? api, SharedPreferences? prefs})
      : _api = api,
        _prefs = prefs {
    _api?.onNaoAutorizado = _sessaoExpirada;
  }

  static AuthService get to => Get.find();

  static const _chaveToken = 'sessao_token';
  static const _chaveUtilizador = 'sessao_utilizador';

  final ApiClient? _api;
  final SharedPreferences? _prefs;

  final user = Rxn<AppUser>();

  bool get isLoggedIn => user.value != null;

  /// Ao abrir a app: retoma a sessão guardada (se houver) e confirma-a com
  /// `GET /api/eu` em segundo plano — sem rede, continua com os dados guardados.
  Future<void> restaurarSessao() async {
    final api = _api;
    final prefs = _prefs;
    if (api == null || prefs == null) return;
    final token = prefs.getString(_chaveToken);
    final guardado = prefs.getString(_chaveUtilizador);
    if (token == null || guardado == null) return;

    api.token = token;
    try {
      _entrar(AppUser.fromJson(
          jsonDecode(guardado) as Map<String, dynamic>,
          baseUrl: api.baseUrl));
    } catch (_) {
      await _esquecer(); // formato antigo/corrompido
      return;
    }
    api.get('/eu').then((json) async {
      await prefs.setString(_chaveUtilizador, jsonEncode(json));
      // Atualiza nome, escola, logótipo e cor, se mudaram no painel
      _entrar(AppUser.fromJson(json as Map<String, dynamic>, baseUrl: api.baseUrl));
    }, onError: (_) {
      // 401 já terminou a sessão (onNaoAutorizado); sem rede, segue offline
    });
  }

  /// Devolve `null` em caso de sucesso, ou a mensagem de erro.
  Future<String?> login(String email, String password) async {
    final api = _api;
    if (api == null) return _loginDemo(email, password);

    try {
      final resposta = await api.post('/login', {
        'email': email.trim(),
        'palavra_passe': password,
      }) as Map<String, dynamic>;
      final json = resposta['utilizador'] as Map<String, dynamic>;
      api.token = resposta['token'] as String;
      await _prefs?.setString(_chaveToken, api.token!);
      await _prefs?.setString(_chaveUtilizador, jsonEncode(json));
      _entrar(AppUser.fromJson(json, baseUrl: api.baseUrl));
      return null;
    } on ApiException catch (e) {
      return e.mensagem;
    }
  }

  Future<void> logout() async {
    await _esquecer();
    user.value = null;
    AppColors.aplicarCor(null);
    if (Get.isRegistered<AttendanceController>()) {
      AttendanceController.to.limpar();
    }
  }

  void _entrar(AppUser u) {
    user.value = u;
    // Depois do login a app veste a identidade da escola
    AppColors.aplicarCor(u.escola.cor);
  }

  Future<void> _esquecer() async {
    _api?.token = null;
    await _prefs?.remove(_chaveToken);
    await _prefs?.remove(_chaveUtilizador);
  }

  /// O servidor recusou o token: volta ao login com uma explicação.
  void _sessaoExpirada() {
    if (!isLoggedIn) return;
    logout();
    Get.offAllNamed(AppRoutes.login);
    AppSnackbar.show(
        'A sessão terminou (expirou, ou a conta ou a escola foi desativada). Entre outra vez.');
  }

  Future<String?> _loginDemo(String email, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!email.contains('@')) return 'Introduza um email válido.';
    if (password.length < 4) return 'Palavra-passe inválida.';

    _entrar(AppUser(
      name: 'Maria Andrade',
      role: 'Coordenação pedagógica',
      email: email.trim(),
      escola: const Escola(
        id: 1,
        nome: 'Escola Secundária Polivalente Cesaltina Ramos',
        sigla: 'E.S.P.C.R',
        cor: Escola.corPadrao,
      ),
      phone: '+238 991 23 45',
    ));
    return null;
  }
}
