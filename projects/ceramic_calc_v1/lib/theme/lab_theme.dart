import 'package:flutter/material.dart';

class LabTheme {
  static const Color terracotta = Color(0xFFC1623D);
  static const Color terracottaLight = Color(0xFFFBEDE6);
  static const Color emerald = Color(0xFF10B981);
  static const Color emeraldLight = Color(0xFFECFDF5);
  static const Color cardBg = Colors.white;
  static const Color borderColor = Color(0xFFE5E7EB);
  static const Color labelGray = Color(0xFF6B7280);
  static const Color pageBg = Color(0xFFF9FAFB);

  static ThemeData themeData() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: pageBg,
      colorScheme: ColorScheme.fromSeed(
        seedColor: terracotta,
        primary: terracotta,
      ),
      fontFamily: 'Roboto',
    );
  }

  static BoxDecoration cardDecoration() {
    return BoxDecoration(
      color: cardBg,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: borderColor),
    );
  }

  static InputDecoration inputDecoration(String label) {
    return InputDecoration(
      labelText: label.toUpperCase(),
      labelStyle: const TextStyle(
        fontSize: 11,
        letterSpacing: 0.5,
        color: labelGray,
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: pageBg,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: borderColor),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  static const TextStyle monoResult = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
  );

  static const TextStyle sectionEyebrow = TextStyle(
    color: terracotta,
    fontSize: 12,
    fontWeight: FontWeight.bold,
    letterSpacing: 1,
  );

  static const TextStyle pageTitle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle pageSubtitle = TextStyle(
    fontSize: 13,
    color: labelGray,
    height: 1.4,
  );

  static BoxDecoration resultHighlight() {
    return BoxDecoration(
      color: emeraldLight,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: emerald.withOpacity(0.3)),
    );
  }
}