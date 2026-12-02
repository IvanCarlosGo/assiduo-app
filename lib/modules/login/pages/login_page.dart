import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../config/api_config.dart';
import '../../../config/app_colors.dart';
import '../../../config/marca.dart';
import '../../../shared/widgets/app_card.dart';
import '../../../shared/widgets/marca.dart';
import '../controllers/login_controller.dart';

class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AutofillGroup(
                child: Form(
                  key: controller.formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Antes do login ainda não se sabe a escola: identidade da plataforma
                      const Center(child: SimboloMarca(size: 76)),
                      const SizedBox(height: 18),
                      const Center(child: NomeMarca(fontSize: 34)),
                      const SizedBox(height: 6),
                      const Text(
                        'Entre com a sua conta institucional',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16, color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 28),
                      AppCard(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _FieldLabel('Email'),
                            TextFormField(
                              controller: controller.emailController,
                              keyboardType: TextInputType.emailAddress,
                              autofillHints: const [AutofillHints.email],
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                hintText: 'nome@escola.cv',
                                prefixIcon: Icon(Icons.mail_outline_rounded),
                              ),
                              validator: controller.validateEmail,
                            ),
                            const SizedBox(height: 18),
                            const _FieldLabel('Palavra-passe'),
                            Obx(
                              () => TextFormField(
                                controller: controller.passwordController,
                                obscureText: controller.obscurePassword.value,
                                autofillHints: const [AutofillHints.password],
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => controller.submit(),
                                decoration: InputDecoration(
                                  hintText: '••••••••',
                                  prefixIcon:
                                      const Icon(Icons.lock_outline_rounded),
                                  suffixIcon: IconButton(
                                    tooltip: controller.obscurePassword.value
                                        ? 'Mostrar'
                                        : 'Ocultar',
                                    icon: Icon(controller.obscurePassword.value
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined),
                                    onPressed: controller.toggleObscure,
                                  ),
                                ),
                                validator: controller.validatePassword,
                              ),
                            ),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: controller.forgotPassword,
                                child: const Text('Esqueceu a palavra-passe?'),
                              ),
                            ),
                            Obx(() {
                              final error = controller.error.value;
                              if (error == null) return const SizedBox.shrink();
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Text(
                                  error,
                                  style: const TextStyle(
                                      color: AppColors.danger,
                                      fontWeight: FontWeight.w600),
                                ),
                              );
                            }),
                            Obx(
                              () => FilledButton(
                                onPressed: controller.loading.value
                                    ? null
                                    : controller.submit,
                                child: controller.loading.value
                                    ? const SizedBox(
                                        height: 22,
                                        width: 22,
                                        child: CircularProgressIndicator(
                                            strokeWidth: 2.5,
                                            color: Colors.white),
                                      )
                                    : const Text('Entrar'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        Marca.slogan,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: Marca.tinta,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        ApiConfig.demo
                            ? 'Demonstração: use qualquer palavra-passe com 4 ou mais caracteres.'
                            : 'Use a conta que a escola lhe criou em Utilizadores.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 13, color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(text,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
    );
  }
}
