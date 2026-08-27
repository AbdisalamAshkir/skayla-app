import 'package:flutter/material.dart';

class AppTheme {
  static const Color primaryColor = Color(0xFF1B4D3E);
  static const Color secondaryColor = Color(0xFFE0EAE7);
  static const Color scaffoldBackgroundColor = Color(0xFFF8F9FA);

  static ThemeData get lightTheme {
    return ThemeData(
      fontFamily: 'Google Sans',
      primaryColor: primaryColor,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        primary: primaryColor,
      ),
      useMaterial3: true,
    );
  }
}
