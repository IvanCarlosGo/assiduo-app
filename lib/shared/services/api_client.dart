import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../config/api_config.dart';

/// Erro devolvido pela API (`{ "erro": "..." }`) ou falha de rede.
class ApiException implements Exception {
  const ApiException(this.status, this.mensagem, {this.dados});

  /// Código HTTP; 0 quando não houve resposta (sem rede, servidor desligado...).
  final int status;
  final String mensagem;

  /// Corpo JSON completo da resposta de erro (ex: `falta_id` num 409).
  final Map<String, dynamic>? dados;

  bool get semLigacao => status == 0;

  @override
  String toString() => 'ApiException($status): $mensagem';
}

/// Cliente HTTP da API: JSON, token "Bearer" e mensagens de erro em português.
class ApiClient {
  ApiClient({http.Client? cliente, String? baseUrl})
      : _http = cliente ?? http.Client(),
        baseUrl = baseUrl ?? ApiConfig.baseUrl;

  final http.Client _http;
  final String baseUrl;

  /// Token da sessão (definido pelo AuthService).
  String? token;

  /// Chamado quando o servidor recusa o token (expirado, conta desativada,
  /// escola suspensa): a app termina a sessão.
  void Function()? onNaoAutorizado;

  Future<dynamic> get(String caminho, {Map<String, String>? query}) =>
      _enviar('GET', caminho, query: query);

  Future<dynamic> post(String caminho, Map<String, dynamic> corpo) =>
      _enviar('POST', caminho, corpo: corpo);

  Future<dynamic> delete(String caminho) => _enviar('DELETE', caminho);

  Future<dynamic> _enviar(
    String metodo,
    String caminho, {
    Map<String, String>? query,
    Map<String, dynamic>? corpo,
  }) async {
    final uri = Uri.parse('$baseUrl/api$caminho')
        .replace(queryParameters: (query?.isEmpty ?? true) ? null : query);
    final pedido = http.Request(metodo, uri)
      ..headers['Accept'] = 'application/json';
    if (token != null) pedido.headers['Authorization'] = 'Bearer $token';
    if (corpo != null) {
      pedido.headers['Content-Type'] = 'application/json; charset=utf-8';
      pedido.body = jsonEncode(corpo);
    }

    final http.Response resposta;
    try {
      resposta = await http.Response.fromStream(
          await _http.send(pedido).timeout(ApiConfig.timeout));
    } on TimeoutException {
      throw const ApiException(
          0, 'O servidor demorou demasiado a responder. Tente outra vez.');
    } catch (_) {
      throw const ApiException(0,
          'Sem ligação ao servidor. Verifique a internet e tente outra vez.');
    }

    final texto = utf8.decode(resposta.bodyBytes);
    final dynamic json = texto.isEmpty ? null : _jsonOuNull(texto);

    if (resposta.statusCode >= 200 && resposta.statusCode < 300) return json;

    final dados = json is Map<String, dynamic> ? json : null;
    final mensagem = dados?['erro'] as String? ??
        'Ocorreu um erro no servidor (${resposta.statusCode}).';
    // No login, 401 só quer dizer credenciais erradas
    if (resposta.statusCode == 401 && caminho != '/login') {
      onNaoAutorizado?.call();
    }
    throw ApiException(resposta.statusCode, mensagem, dados: dados);
  }

  static dynamic _jsonOuNull(String texto) {
    try {
      return jsonDecode(texto);
    } on FormatException {
      return null;
    }
  }
}
