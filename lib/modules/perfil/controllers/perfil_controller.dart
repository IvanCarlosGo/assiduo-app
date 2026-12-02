import 'package:get/get.dart';

import '../../../routes/app_routes.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/services/auth_service.dart';

class PerfilController extends GetxController {
  final AuthService _auth = Get.find();

  final notifications = true.obs;

  AppUser? get user => _auth.user.value;

  void setNotifications(bool value) => notifications.value = value;

  Future<void> logout() async {
    await _auth.logout();
    Get.offAllNamed(AppRoutes.login);
  }
}
