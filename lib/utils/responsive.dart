import 'package:flutter/widgets.dart';

abstract final class Breakpoints {
  /// A partir desta largura usa-se navegação lateral e layouts em colunas.
  static const tablet = 720.0;

  /// A partir desta largura a navegação lateral mostra as legendas.
  static const desktop = 1100.0;
}

extension ResponsiveContext on BuildContext {
  double get screenWidth => MediaQuery.sizeOf(this).width;
  bool get isMobile => screenWidth < Breakpoints.tablet;
  bool get isTablet =>
      screenWidth >= Breakpoints.tablet && screenWidth < Breakpoints.desktop;
  bool get isDesktop => screenWidth >= Breakpoints.desktop;
}
