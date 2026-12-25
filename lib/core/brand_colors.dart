import 'package:flutter/material.dart';

abstract final class EportBrandColors {
  static const Color darkBlue = Color(0xFF1E40AF);
  static const Color primary = Color(0xFF2563EB);
  static const Color lightBlue = Color(0xFF3B82F6);

  static const Color primaryLight = Color(0xFFEAF1FF);
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFFFFFF);

  static const Color textPrimary = Color(0xFF15243B);
  static const Color textSecondary = Color(0xFF64748B);

  static const Color border = Color(0xFFE2E8F0);
  static const Color divider = Color(0xFFEDF1F5);

  static const Color success = Color(0xFF16803D);
  static const Color successLight = Color(0xFFEAF8EE);

  static const Color warning = Color(0xFFB45309);
  static const Color warningLight = Color(0xFFFFF4DC);

  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEECEC);

  static const LinearGradient gradient = LinearGradient(
    begin: Alignment(-1, -0.65),
    end: Alignment(1, 0.65),
    colors: [darkBlue, primary, lightBlue],
    stops: [0.0, 0.5, 1.0],
  );
}
