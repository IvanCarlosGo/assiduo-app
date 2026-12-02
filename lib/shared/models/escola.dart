import 'package:flutter/painting.dart';

/// Escola do utilizador, com a sua identidade (definida no painel da plataforma).
class Escola {
  const Escola({
    required this.id,
    required this.nome,
    this.sigla,
    this.logoUrl,
    required this.cor,
  });

  /// Cor por omissão das escolas (igual a `COR_PADRAO` no servidor).
  static const corPadrao = Color(0xFF223C2F);

  final int id;
  final String nome;
  final String? sigla;

  /// URL completo do logótipo, ou `null` se a escola não tiver logótipo.
  final String? logoUrl;
  final Color cor;

  /// Nome curto para cabeçalhos: a sigla, ou o nome se não houver sigla.
  String get nomeCurto =>
      (sigla != null && sigla!.trim().isNotEmpty) ? sigla! : nome;

  /// Monograma usado quando não há logótipo ("E.S.P.C.R" -> "ES").
  String get monograma {
    final base = (sigla != null && sigla!.trim().isNotEmpty)
        ? sigla!.replaceAll(RegExp(r'[^A-Za-zÀ-ÿ0-9]'), '')
        : nome
            .split(RegExp(r'\s+'))
            .where((p) => p.length > 2)
            .map((p) => p[0])
            .join();
    if (base.isEmpty) return '?';
    return base.substring(0, base.length < 2 ? base.length : 2).toUpperCase();
  }

  /// A partir do objeto `escola` devolvido por `POST /api/login` (docs/API.md).
  /// [baseUrl] é o endereço do servidor, usado para completar o caminho do logótipo.
  factory Escola.fromJson(Map<String, dynamic> json, {required String baseUrl}) {
    final logo = json['logo'] as String?;
    return Escola(
      id: json['id'] as int,
      nome: json['nome'] as String,
      sigla: json['sigla'] as String?,
      logoUrl: logo == null ? null : '$baseUrl$logo',
      cor: _corDeHex(json['cor'] as String?) ?? corPadrao,
    );
  }

  static Color? _corDeHex(String? hex) {
    if (hex == null || !RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(hex)) return null;
    return Color(0xFF000000 | int.parse(hex.substring(1), radix: 16));
  }
}
