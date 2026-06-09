import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Primary
  static const Color primary = Color(0xFFFF6B35);
  static const Color primaryDark = Color(0xFFE55A24);
  static const Color primaryLight = Color(0xFFFF8C5A);
  static const Color primarySurface = Color(0xFFFFF0EB);

  // Secondary
  static const Color secondary = Color(0xFF2D3436);
  static const Color secondaryLight = Color(0xFF636E72);

  // Accent
  static const Color accent = Color(0xFF00B894);
  static const Color accentLight = Color(0xFF55EFC4);

  // Semantic
  static const Color success = Color(0xFF00B894);
  static const Color warning = Color(0xFFFDCB6E);
  static const Color error = Color(0xFFD63031);
  static const Color info = Color(0xFF0984E3);

  // Neutrals - Light
  static const Color backgroundLight = Color(0xFFFAFAFA);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color cardLight = Color(0xFFFFFFFF);
  static const Color dividerLight = Color(0xFFEEEEEE);
  static const Color textPrimaryLight = Color(0xFF2D3436);
  static const Color textSecondaryLight = Color(0xFF636E72);
  static const Color textHintLight = Color(0xFFB2BEC3);

  // Neutrals - Dark
  static const Color backgroundDark = Color(0xFF121212);
  static const Color surfaceDark = Color(0xFF1E1E1E);
  static const Color cardDark = Color(0xFF2A2A2A);
  static const Color dividerDark = Color(0xFF333333);
  static const Color textPrimaryDark = Color(0xFFF5F5F5);
  static const Color textSecondaryDark = Color(0xFFB0B0B0);
  static const Color textHintDark = Color(0xFF757575);

  // Stars
  static const Color starActive = Color(0xFFFDCB6E);
  static const Color starInactive = Color(0xFFDFE6E9);

  // Status
  static const Color statusPending = Color(0xFFFDCB6E);
  static const Color statusConfirmed = Color(0xFF74B9FF);
  static const Color statusPreparing = Color(0xFFA29BFE);
  static const Color statusDelivering = Color(0xFF00B894);
  static const Color statusDelivered = Color(0xFF00B894);
  static const Color statusCancelled = Color(0xFFD63031);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkGradient = LinearGradient(
    colors: [Color(0xFF2D3436), Color(0xFF636E72)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0x00000000), Color(0xCC000000)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
