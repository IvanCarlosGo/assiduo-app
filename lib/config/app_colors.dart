import 'package:flutter/material.dart';

import 'marca.dart';

/// Paleta de cores da aplicação.
///
/// As cores `primary*` são a identidade de quem está a usar a app: antes do
/// login são as da plataforma ([Marca]); depois do login passam a ser as da
/// escola ([aplicarCor]). As restantes são fixas.
abstract final class AppColors {
  /// Cor principal atual; a app reconstrói o tema quando muda.
  static final corPrincipal = ValueNotifier<Color>(Marca.azul);

  static Color get _primary => corPrincipal.value;

  static Color get primary => _primary;
  static Color get primaryDark => Color.lerp(_primary, Colors.black, 0.15)!;
  static Color get primaryDeep => Color.lerp(_primary, Colors.black, 0.35)!;
  static Color get primarySoft => Color.lerp(_primary, Colors.white, 0.9)!;

  /// Usa [cor] (a cor da escola) como cor principal; `null` volta à da plataforma.
  static void aplicarCor(Color? cor) => corPrincipal.value = cor ?? Marca.azul;

  static const background = Color(0xFFF2F5FA);
  static const surface = Colors.white;
  static const surfaceMuted = Color(0xFFF4F6FA);
  static const border = Color(0xFFDDE3EC);

  static const textPrimary = Color(0xFF0F1B33);
  static const textSecondary = Color(0xFF5B6577);
  static const navy = Marca.tinta;

  static const warning = Color(0xFF8A5300);
  static const warningSoft = Color(0xFFFFF3DE);

  static const success = Color(0xFF1E6B3A);
  static const successSoft = Color(0xFFE5F3EA);
  static const successBorder = Color(0xFFBFDCC8);

  static const danger = Color(0xFFB01E1E);
  static const dangerSoft = Color(0xFFFCE8E8);

  static const neutralSoft = Color(0xFFEDF0F5);
}
