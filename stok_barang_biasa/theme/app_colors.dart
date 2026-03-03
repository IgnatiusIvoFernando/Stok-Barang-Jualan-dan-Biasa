import 'package:flutter/material.dart';

class AppColors {
  // Warna Brand
  static const Color primary = Colors.orange;
  static const Color primaryDark = Color(0xFFE65100);
  static const Color primaryLight = Color(0xFFFFCC80);

  static const Color secondary = Colors.amber;
  static const Color secondaryAccent = Colors.amberAccent;

  // Warna Background
  static final Color backgroundLight = Colors.amber.shade50;
  static final Color backgroundGradientStart = Colors.amber.shade100;
  static final Color backgroundGradientEnd = Colors.orange.shade200;

  // Warna Drawer
  static final Color drawerHeaderStart = Colors.orange.shade400;
  static final Color drawerHeaderEnd = Colors.orange.shade700;

  // Warna Teks
  static final Color textBrown = Colors.brown.shade400;
  static const Color textWhite = Colors.white;
  static const Color textBlack = Colors.black87;

  // Status
  static const Color success = Colors.green;
  static final Color successLight = Colors.green.shade50;
  static const Color warning = Colors.orangeAccent;
  static const Color error = Colors.red;
  static final Color errorLight = Colors.red.shade50;

  static const Color delete = Colors.deepOrange;

  // Border dan Shadow
  static final Color shadow = Colors.orange.withOpacity(0.4);
  static final Color lightShadow = Colors.grey.withOpacity(0.1);
  static final Color border = Colors.white;
}
