import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_theme.dart';

class AppHelpers {
  // Show snackbar
  static void showSnackbar({
    required String title,
    required String message,
    SnackbarType type = SnackbarType.info,
  }) {
    Color bg;
    IconData icon;
    switch (type) {
      case SnackbarType.success:
        bg = AppTheme.success;
        icon = Icons.check_circle_outline_rounded;
        break;
      case SnackbarType.error:
        bg = AppTheme.error;
        icon = Icons.error_outline_rounded;
        break;
      case SnackbarType.warning:
        bg = AppTheme.warning;
        icon = Icons.warning_amber_rounded;
        break;
      default:
        bg = AppTheme.info;
        icon = Icons.info_outline_rounded;
    }

    Get.snackbar(
      title,
      message,
      backgroundColor: bg,
      colorText: Colors.white,
      icon: Icon(icon, color: Colors.white),
      snackPosition: SnackPosition.TOP,
      borderRadius: 14,
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    );
  }

  // Format currency
  static String formatCurrency(double amount) {
    return '\$${amount.toStringAsFixed(2)}';
  }

  // Format date
  static String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Show loading dialog
  static void showLoading({String message = 'Loading...'}) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Row(
          children: [
            const CircularProgressIndicator(color: AppTheme.primary),
            const SizedBox(width: 16),
            Text(message, style: const TextStyle(fontFamily: 'Poppins')),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }

  // Hide loading dialog
  static void hideLoading() {
    if (Get.isDialogOpen ?? false) Get.back();
  }
}

enum SnackbarType { success, error, warning, info }
