import 'package:get/get.dart';

import '../modules/abertura/pages/abertura_page.dart';
import '../modules/login/bindings/login_binding.dart';
import '../modules/login/pages/login_page.dart';
import '../shared/bindings/shell_binding.dart';
import '../shared/widgets/main_shell.dart';
import 'app_middlewares.dart';
import 'app_routes.dart';

/// Tabela de rotas GetX.
///
/// As quatro secções principais usam o [MainShell] (barra inferior /
/// lateral). Os controllers dessas secções são permanentes (ver
/// [ShellBinding]), por isso o estado mantém-se ao trocar de separador.
abstract final class AppPages {
  static const initial = AppRoutes.abertura;

  static GetPage _tab(String name, int index) => GetPage(
        name: name,
        page: () => MainShell(index: index),
        binding: ShellBinding(),
        middlewares: [AuthMiddleware()],
        transition: Transition.noTransition,
      );

  static final routes = <GetPage>[
    GetPage(
      name: AppRoutes.abertura,
      page: () => const AberturaPage(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginPage(),
      binding: LoginBinding(),
      middlewares: [GuestMiddleware()],
      transition: Transition.fadeIn,
    ),
    _tab(AppRoutes.inicio, 0),
    _tab(AppRoutes.professores, 1),
    _tab(AppRoutes.horario, 2),
    _tab(AppRoutes.perfil, 3),
  ];

  static final unknownRoute = GetPage(
    name: '/nao-encontrado',
    page: () => const LoginPage(),
    binding: LoginBinding(),
    middlewares: [GuestMiddleware()],
  );
}
