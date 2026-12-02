import 'package:flutter/material.dart';

/// Identidade da plataforma (o produto). Igual a `config/marca.js` no servidor.
///
/// Cada escola tem a sua própria identidade (nome, sigla, logótipo e cor —
/// ver [Escola]); a marca da plataforma aparece onde ainda não há escola
/// (ícone da app, login) e como assinatura discreta depois do login.
abstract final class Marca {
  static const nome = 'Assídua';
  static const slogan = 'Cada aula conta.';
  static const descricao = 'Gestão da assiduidade dos professores';

  /// Azul Atlântico — cor principal.
  static const azul = Color(0xFF1B4BC2);

  /// Azul-tinta — fundos escuros e texto de destaque.
  static const tinta = Color(0xFF0E1F4D);

  /// Amarelo Sol — acento (as estrelas da bandeira de Cabo Verde).
  static const sol = Color(0xFFF6B900);

  /// Fundo suave.
  static const nevoa = Color(0xFFE8EEFB);
}
