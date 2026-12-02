import 'package:flutter/foundation.dart';

/// Ligação ao servidor (API documentada em `gestao-escolar/docs/API.md`).
///
/// O endereço define-se ao compilar/correr:
///
///     flutter run --dart-define=API_URL=http://192.168.1.10:3000
///
/// Sem `API_URL` usa-se o servidor local de desenvolvimento: `10.0.2.2` no
/// emulador Android (o "localhost" do computador) e o próprio anfitrião, porta
/// 3000, na web e no resto.
///
/// `--dart-define=DEMO=true` liga o modo de demonstração: dados simulados, sem
/// servidor (é também o modo usado nos testes).
abstract final class ApiConfig {
  static const _apiUrl = String.fromEnvironment('API_URL');

  /// Modo de demonstração (sem servidor).
  static bool demo = const bool.fromEnvironment('DEMO');

  static String get baseUrl {
    if (_apiUrl.isNotEmpty) return _apiUrl.replaceAll(RegExp(r'/+$'), '');
    if (kIsWeb) return '${Uri.base.scheme}://${Uri.base.host}:3000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  static const timeout = Duration(seconds: 15);

  /// De quanto em quanto tempo se voltam a ler as faltas (registos feitos
  /// noutros telemóveis ou no site da escola).
  static const atualizarFaltas = Duration(minutes: 2);
}
