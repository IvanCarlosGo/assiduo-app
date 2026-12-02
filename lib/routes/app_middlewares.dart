import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../shared/services/auth_service.dart';
import 'app_routes.dart';

/// Protege as rotas internas: sem sessão, redireciona para o login.
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) =>
      AuthService.to.isLoggedIn ? null : const RouteSettings(name: AppRoutes.login);
}

/// Com sessão iniciada, o login redireciona para o início.
class GuestMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) =>
      AuthService.to.isLoggedIn ? const RouteSettings(name: AppRoutes.inicio) : null;
}
