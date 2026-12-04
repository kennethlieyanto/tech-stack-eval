import 'package:flutter/material.dart';

class FoodHubColors {
  const FoodHubColors._();

  static const coral = Color(0xFFE5482F);
  static const coralDark = Color(0xFFC93A24);
  static const coralSoft = Color(0xFFFFE9E3);
  static const ink = Color(0xFF1E1B18);
  static const muted = Color(0xFF6B6560);
  static const faint = Color(0xFF9A9089);
  static const cream = Color(0xFFFFF8F3);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFF1E4DA);
  static const amber = Color(0xFFFFB020);
  static const green = Color(0xFF1D9A6C);
  static const red = Color(0xFFD64545);
  static const pageBackground = Color(0xFFEEE7E1);
}

ThemeData buildFoodHubTheme() {
  const scheme = ColorScheme(
    brightness: Brightness.light,
    primary: FoodHubColors.coral,
    onPrimary: Colors.white,
    primaryContainer: FoodHubColors.coralSoft,
    onPrimaryContainer: FoodHubColors.coralDark,
    secondary: FoodHubColors.amber,
    onSecondary: FoodHubColors.ink,
    secondaryContainer: Color(0xFFFFF1D6),
    onSecondaryContainer: Color(0xFF6B4700),
    tertiary: FoodHubColors.green,
    onTertiary: Colors.white,
    error: FoodHubColors.red,
    onError: Colors.white,
    surface: FoodHubColors.surface,
    onSurface: FoodHubColors.ink,
    onSurfaceVariant: FoodHubColors.muted,
    outline: FoodHubColors.line,
    outlineVariant: Color(0xFFF7EFEA),
    shadow: Color(0x1A000000),
    scrim: Color(0x66000000),
    inverseSurface: FoodHubColors.ink,
    onInverseSurface: Colors.white,
    inversePrimary: FoodHubColors.coralSoft,
  );

  final base = ThemeData(
    useMaterial3: true,
    fontFamily: 'PlusJakartaSans',
    colorScheme: scheme,
    scaffoldBackgroundColor: FoodHubColors.cream,
    splashFactory: InkSparkle.splashFactory,
  );

  const displayStyle = TextStyle(
    fontSize: 30,
    height: 1.08,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.9,
    color: FoodHubColors.ink,
  );
  const headingStyle = TextStyle(
    fontSize: 22,
    height: 1.15,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.5,
    color: FoodHubColors.ink,
  );
  const sectionStyle = TextStyle(
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
    color: FoodHubColors.ink,
  );
  const bodyStyle = TextStyle(
    fontSize: 13,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: FoodHubColors.ink,
  );
  const captionStyle = TextStyle(
    fontSize: 11,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: FoodHubColors.muted,
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      displaySmall: displayStyle,
      headlineMedium: headingStyle,
      headlineSmall: headingStyle.copyWith(fontSize: 20),
      titleLarge: sectionStyle,
      titleMedium: sectionStyle.copyWith(fontSize: 14),
      titleSmall: sectionStyle.copyWith(fontSize: 12),
      bodyLarge: bodyStyle.copyWith(fontSize: 14),
      bodyMedium: bodyStyle,
      bodySmall: captionStyle,
      labelLarge: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: FoodHubColors.ink,
      ),
      labelMedium: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: FoodHubColors.muted,
      ),
      labelSmall: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        color: FoodHubColors.muted,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: FoodHubColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: const TextStyle(
        color: FoodHubColors.faint,
        fontSize: 13,
        fontWeight: FontWeight.w400,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: FoodHubColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: FoodHubColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: FoodHubColors.coral, width: 1.4),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: FoodHubColors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: FoodHubColors.red, width: 1.4),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: FoodHubColors.coral,
        foregroundColor: Colors.white,
        disabledBackgroundColor: FoodHubColors.coral.withValues(alpha: 0.45),
        disabledForegroundColor: Colors.white70,
        minimumSize: const Size(0, 52),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: FoodHubColors.ink,
        backgroundColor: FoodHubColors.surface,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        side: const BorderSide(color: FoodHubColors.line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: FoodHubColors.coral,
        textStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: FoodHubColors.ink,
      contentTextStyle: const TextStyle(
        fontFamily: 'PlusJakartaSans',
        color: Colors.white,
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
      ),
      insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 8,
    ),
    dividerTheme: const DividerThemeData(
      color: FoodHubColors.line,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: FoodHubColors.coral,
      linearTrackColor: FoodHubColors.coralSoft,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: FoodHubColors.cream,
      surfaceTintColor: Colors.transparent,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
      },
    ),
  );
}
