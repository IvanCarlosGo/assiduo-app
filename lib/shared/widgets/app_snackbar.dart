import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';

/// Snackbars da aplicação (via GetX — não precisam de BuildContext).
abstract final class AppSnackbar {
  static void show(
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    Get.closeAllSnackbars();
    Get.showSnackbar(
      GetSnackBar(
        message: message,
        duration: const Duration(seconds: 4),
        backgroundColor: AppColors.navy,
        borderRadius: 12,
        margin: const EdgeInsets.all(16),
        maxWidth: 560,
        snackPosition: SnackPosition.BOTTOM,
        mainButton: actionLabel == null
            ? null
            : TextButton(
                onPressed: () {
                  Get.closeCurrentSnackbar();
                  onAction?.call();
                },
                child: Text(
                  actionLabel,
                  style: const TextStyle(
                    color: Color(0xFF8DB4FF),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
      ),
    );
  }
}
