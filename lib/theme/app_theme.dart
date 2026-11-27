import 'package:flutter/material.dart';

class StatusColorPair {
  final Color text;
  final Color background;

  const StatusColorPair({required this.text, required this.background});
}

class AppTheme {
  // Primary brand palette
  static const Color navy = Color(0xFF0F2A44);
  static const Color teal = Color(0xFF0EA5A4);
  static const Color lightTealAccent = Color(0xFF7DD3D8);

  // Surface and backgrounds
  static const Color pageBackground = Color(0xFFF4F6F8);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color cardBorder = Color(0xFFE2E8F0);

  // Typography colours
  static const Color bodyText = Color(0xFF334155);
  static const Color mutedText = Color(0xFF64748B);
  static const Color lightTextOnNavy = Color(0xFFCBD5E1);

  // Status and accent colours
  static const Color successGreen = Color(0xFF16A34A);
  static const Color errorRed = Color(0xFFDC2626);
  static const Color blue = Color(0xFF2563EB);
  static const Color orange = Color(0xFFEA580C);
  static const Color purple = Color(0xFF7C3AED);
  static const Color amber = Color(0xFFD97706);
  static const Color lightNavyText = Color(0xFF94A3B8);

  // Status colours (only used for statuses)
  static const Color statusGreenText = Color(0xFF166534);
  static const Color statusGreenBg = Color(0xFFDCFCE7);

  static const Color statusAmberText = Color(0xFF92400E);
  static const Color statusAmberBg = Color(0xFFFEF3C7);

  static const Color statusRedText = Color(0xFF991B1B);
  static const Color statusRedBg = Color(0xFFFEE2E2);

  static const Color statusBlueText = Color(0xFF075985);
  static const Color statusBlueBg = Color(0xFFE0F2FE);

  // Mapping helper for status pill styling
  static StatusColorPair getStatusColors(String status) {
    final lower = status.trim().toLowerCase();
    if (lower == 'paid' ||
        lower == 'present' ||
        lower == 'approved' ||
        lower == 'resolved' ||
        lower == 'completed' ||
        lower == 'checked in') {
      return const StatusColorPair(
        text: statusGreenText,
        background: statusGreenBg,
      );
    } else if (lower == 'pending' ||
        lower == 'late' ||
        lower == 'in progress' ||
        lower == 'pinned') {
      return const StatusColorPair(
        text: statusAmberText,
        background: statusAmberBg,
      );
    } else if (lower == 'rejected' ||
        lower == 'absent' ||
        lower == 'checked out') {
      return const StatusColorPair(
        text: statusRedText,
        background: statusRedBg,
      );
    } else if (lower == 'office' ||
        lower == 'leave' ||
        lower == 'open' ||
        lower == 'upcoming') {
      return const StatusColorPair(
        text: statusBlueText,
        background: statusBlueBg,
      );
    }

    // Default neutral status
    return const StatusColorPair(
      text: bodyText,
      background: cardBorder,
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: pageBackground,
      colorScheme: ColorScheme.fromSeed(
        seedColor: navy,
        primary: navy,
        secondary: teal,
        surface: cardBackground,
      ),
      cardTheme: CardThemeData(
        color: cardBackground,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: cardBorder, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: const DividerThemeData(
        color: cardBorder,
        thickness: 1,
        space: 24,
      ),
      textTheme: const TextTheme(
        bodyLarge: TextStyle(color: bodyText, fontSize: 16),
        bodyMedium: TextStyle(color: bodyText, fontSize: 14),
        bodySmall: TextStyle(color: mutedText, fontSize: 12),
        titleLarge: TextStyle(
          color: navy,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        titleMedium: TextStyle(
          color: navy,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
        titleSmall: TextStyle(
          color: navy,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
