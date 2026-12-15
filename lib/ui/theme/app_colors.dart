// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Token warna terkunci untuk tema "Clean Studio Light + Dark Hero Contrast"
/// sesuai `docs/02-DESIGN_SYSTEM.md`.
///
/// Dilarang menulis kode warna Hex langsung di widget layar (`screens/`).
abstract final class AppColors {
  // Permukaan & Latar
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceSubtle = Color(0xFFF1F5F9);
  static const Color surfaceDark = Color(0xFF0F172A);
  static const Color surfaceDarkAccent = Color(0xFF1E293B);
  static const Color border = Color(0xFFE2E8F0);

  // Aksen Utama (Teal Modern)
  static const Color primary = Color(0xFF0D9488);
  static const Color primaryBright = Color(0xFF2DD4BF);
  static const Color primaryDark = Color(0xFF0F766E);
  static const Color primarySoft = Color(0xFFCCFBF1);

  // Tipografi
  static const Color textPrimary = Color(0xFF0F172A);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94A3B8);
  static const Color textOnDark = Color(0xFFF8FAFC);
  static const Color textOnDarkMuted = Color(0xFFCBD5E1);

  // Status & Feedback
  static const Color error = Color(0xFFDC2626);
  static const Color errorSoft = Color(0xFFFEE2E2);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFDCFCE7);

  // Warna Semantik Canvas & Evaluasi
  static const Color canvasBoundingBox = Color(0xFF0D9488);
  static const Color canvasDimOverlay = Color(0x730F172A); // 45%
  static const Color brushForeground = Color(0xA616A34A); // 65%
  static const Color brushBackground = Color(0xA6DC2626); // 65%
  static const Color evalTruePositive = Color(0x7316A34A); // 45%
  static const Color evalFalsePositive = Color(0x8CDC2626); // 55%
  static const Color evalFalseNegative = Color(0x8C2563EB); // 55%
  static const Color checkerLight = Color(0xFFFFFFFF);
  static const Color checkerDark = Color(0xFFE2E8F0);
  static const Color canvasSolidBlack = Color(0xFF000000);
}
