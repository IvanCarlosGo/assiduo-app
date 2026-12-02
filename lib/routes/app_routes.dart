abstract final class AppRoutes {
  /// Ecrã de abertura da marca (rota inicial).
  static const abertura = '/';
  static const login = '/login';
  static const inicio = '/inicio';
  static const professores = '/professores';
  static const horario = '/horario';
  static const perfil = '/perfil';

  /// Ordem dos separadores da navegação principal.
  static const tabs = [inicio, professores, horario, perfil];
}
