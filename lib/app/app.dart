import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_colors.dart';
import '../config/app_constants.dart';
import '../config/app_theme.dart';
import '../routes/app_pages.dart';
import 'initial_binding.dart';

class GestaoEscolarApp extends StatelessWidget {
  const GestaoEscolarApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Antes do login: cores da plataforma; depois: cores da escola
    return ValueListenableBuilder<Color>(
      valueListenable: AppColors.corPrincipal,
      builder: (context, _, _) => GetMaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        initialBinding: InitialBinding(),
        initialRoute: AppPages.initial,
        getPages: AppPages.routes,
        unknownRoute: AppPages.unknownRoute,
        defaultTransition: Transition.fadeIn,
      ),
    );
  }
}
