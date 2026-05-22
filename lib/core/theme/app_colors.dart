import 'package:flutter/material.dart';

/// Ethereal Essence color palette from the Figma design system.
/// Soft, luminous light theme with warm pink/red accents.
class AppColors {
  AppColors._();

  // ── Primary ──
  static const Color primary = Color(0xFFB60E3D);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFDA3054);
  static const Color onPrimaryContainer = Color(0xFFFFFBFF);
  static const Color inversePrimary = Color(0xFFFFB2B8);

  // ── Secondary ──
  static const Color secondary = Color(0xFF9B4053);
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFFF8FA3);
  static const Color onSecondaryContainer = Color(0xFF792539);

  // ── Tertiary ──
  static const Color tertiary = Color(0xFF6A575D);
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFF846F75);
  static const Color onTertiaryContainer = Color(0xFFFFFBFF);

  // ── Error ──
  static const Color error = Color(0xFFBA1A1A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color onErrorContainer = Color(0xFF93000A);

  // ── Surface ──
  static const Color surface = Color(0xFFFCF9F8);
  static const Color surfaceDim = Color(0xFFDCD9D9);
  static const Color surfaceBright = Color(0xFFFCF9F8);
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF6F3F2);
  static const Color surfaceContainer = Color(0xFFF0EDED);
  static const Color surfaceContainerHigh = Color(0xFFEAE7E7);
  static const Color surfaceContainerHighest = Color(0xFFE5E2E1);
  static const Color onSurface = Color(0xFF1C1B1B);
  static const Color onSurfaceVariant = Color(0xFF5A4042);
  static const Color inverseSurface = Color(0xFF313030);
  static const Color inverseOnSurface = Color(0xFFF3F0EF);
  static const Color surfaceTint = Color(0xFFBA1340);

  // ── Outline ──
  static const Color outline = Color(0xFF8E6F71);
  static const Color outlineVariant = Color(0xFFE2BEC0);

  // ── Background ──
  static const Color background = Color(0xFFFCF9F8);
  static const Color onBackground = Color(0xFF1C1B1B);

  // ── Fixed Colors ──
  static const Color primaryFixed = Color(0xFFFFDADB);
  static const Color primaryFixedDim = Color(0xFFFFB2B8);
  static const Color secondaryFixed = Color(0xFFFFD9DD);
  static const Color secondaryFixedDim = Color(0xFFFFB2BD);
  static const Color tertiaryFixed = Color(0xFFF6DCE3);
  static const Color tertiaryFixedDim = Color(0xFFD9C0C7);

  // ── Gradient helpers ──
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryContainer, secondaryContainer],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient heroBackgroundGradient = LinearGradient(
    colors: [
      Color(0x14DA3054), // primaryContainer at ~8%
      Color(0x00DA3054),
    ],
    begin: Alignment.topRight,
    end: Alignment.center,
  );

  // ── Ambient glow shadow ──
  static List<BoxShadow> get ambientGlow => [
        BoxShadow(
          color: primaryContainer.withValues(alpha: 0.15),
          blurRadius: 30,
          offset: const Offset(0, 10),
        ),
      ];

  static List<BoxShadow> get softGlow => [
        BoxShadow(
          color: primaryContainer.withValues(alpha: 0.04),
          blurRadius: 40,
          offset: const Offset(0, 20),
        ),
      ];
}
