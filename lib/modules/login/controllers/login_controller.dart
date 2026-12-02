import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

import '../../../config/api_config.dart';
import '../../../routes/app_routes.dart';
import '../../../shared/services/auth_service.dart';
import '../../../shared/widgets/app_snackbar.dart';

class LoginController extends GetxController {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController(
      text: ApiConfig.demo ? 'maria.andrade@escola.cv' : null);
  final passwordController = TextEditingController();

  final obscurePassword = true.obs;
  final loading = false.obs;
  final error = RxnString();

  void toggleObscure() => obscurePassword.toggle();

  String? validateEmail(String? v) =>
      (v == null || !v.contains('@')) ? 'Introduza um email válido' : null;

  String? validatePassword(String? v) {
    if (v == null || v.isEmpty) return 'Introduza a palavra-passe';
    if (ApiConfig.demo && v.length < 4) return 'Mínimo de 4 caracteres';
    return null;
  }

  Future<void> submit() async {
    if (loading.value || !(formKey.currentState?.validate() ?? false)) return;
    loading.value = true;
    error.value = null;

    final result = await AuthService.to
        .login(emailController.text, passwordController.text);

    loading.value = false;
    error.value = result;
    if (result == null) Get.offAllNamed(AppRoutes.inicio);
  }

  void forgotPassword() =>
      AppSnackbar.show('Contacte a secretaria para recuperar o acesso.');

  @override
  void onClose() {
    emailController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
