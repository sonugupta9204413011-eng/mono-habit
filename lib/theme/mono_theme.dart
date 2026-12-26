import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// Pure black & white Material 3 design tokens and themes for Mono.
class MonoColors {
  const MonoColors._();

  // Light palette
  static const Color lightBackground = Color(0xFFFFFFFF);
  static const Color lightSurface = Color(0xFFF7F7F7);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFEDEDED);
  static const Color lightBorder = Color(0xFFE5E5E5);
  static const Color lightBorderStrong = Color(0xFFCFCFCF);
  static const Color lightInk = Color(0xFF0A0A0A);
  static const Color lightInkSecondary = Color(0xFF5C5C5C);
  static const Color lightInkMuted = Color(0xFF8F8F8F);

  // Dark palette
  static const Color darkBackground = Color(0xFF000000);
  static const Color darkSurface = Color(0xFF111111);
  static const Color darkSurfaceElevated = Color(0xFF1A1A1A);
  static const Color darkSurfaceMuted = Color(0xFF222222);
  static const Color darkBorder = Color(0xFF262626);
  static const Color darkBorderStrong = Color(0xFF3A3A3A);
  static const Color darkInk = Color(0xFFFAFAFA);
  static const Color darkInkSecondary = Color(0xFFA3A3A3);
  static const Color darkInkMuted = Color(0xFF6B6B6B);
}

class MonoRadius {
  const MonoRadius._();

  static const double sm = 10;
  static const double md = 16;
  static const double lg = 22;
  static const double xl = 28;
  static const double pill = 999;
}

class MonoTheme {
  const MonoTheme._();

  static ThemeData light() {
    const scheme = ColorScheme.light(
      primary: MonoColors.lightInk,
      onPrimary: Colors.white,
      primaryContainer: MonoColors.lightSurfaceMuted,
      onPrimaryContainer: MonoColors.lightInk,
      secondary: MonoColors.lightInkSecondary,
      onSecondary: Colors.white,
      secondaryContainer: MonoColors.lightSurface,
      onSecondaryContainer: MonoColors.lightInk,
      surface: MonoColors.lightBackground,
      onSurface: MonoColors.lightInk,
      onSurfaceVariant: MonoColors.lightInkSecondary,
      surfaceContainerLowest: MonoColors.lightBackground,
      surfaceContainerLow: MonoColors.lightSurface,
      surfaceContainer: MonoColors.lightSurface,
      surfaceContainerHigh: MonoColors.lightSurfaceMuted,
      surfaceContainerHighest: MonoColors.lightBorder,
      outline: MonoColors.lightBorderStrong,
      outlineVariant: MonoColors.lightBorder,
      error: MonoColors.lightInk,
      onError: Colors.white,
    );

    return _buildTheme(
      scheme: scheme,
      scaffoldBg: MonoColors.lightBackground,
      cardColor: MonoColors.lightSurfaceElevated,
      borderColor: MonoColors.lightBorder,
      mutedInk: MonoColors.lightInkSecondary,
      brightness: Brightness.light,
    );
  }

  static ThemeData dark() {
    const scheme = ColorScheme.dark(
      primary: MonoColors.darkInk,
      onPrimary: Colors.black,
      primaryContainer: MonoColors.darkSurfaceMuted,
      onPrimaryContainer: MonoColors.darkInk,
      secondary: MonoColors.darkInkSecondary,
      onSecondary: Colors.black,
      secondaryContainer: MonoColors.darkSurfaceElevated,
      onSecondaryContainer: MonoColors.darkInk,
      surface: MonoColors.darkBackground,
      onSurface: MonoColors.darkInk,
      onSurfaceVariant: MonoColors.darkInkSecondary,
      surfaceContainerLowest: MonoColors.darkBackground,
      surfaceContainerLow: MonoColors.darkSurface,
      surfaceContainer: MonoColors.darkSurface,
      surfaceContainerHigh: MonoColors.darkSurfaceElevated,
      surfaceContainerHighest: MonoColors.darkSurfaceMuted,
      outline: MonoColors.darkBorderStrong,
      outlineVariant: MonoColors.darkBorder,
      error: MonoColors.darkInk,
      onError: Colors.black,
    );

    return _buildTheme(
      scheme: scheme,
      scaffoldBg: MonoColors.darkBackground,
      cardColor: MonoColors.darkSurface,
      borderColor: MonoColors.darkBorder,
      mutedInk: MonoColors.darkInkSecondary,
      brightness: Brightness.dark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required Color scaffoldBg,
    required Color cardColor,
    required Color borderColor,
    required Color mutedInk,
    required Brightness brightness,
  }) {
    final isDark = brightness == Brightness.dark;
    const tabular = [FontFeature.tabularFigures()];

    final textTheme = TextTheme(
      displaySmall: TextStyle(
        fontSize: 34,
        fontWeight: FontWeight.w700,
        letterSpacing: -1.2,
        height: 1.1,
        color: scheme.onSurface,
        fontFeatures: tabular,
      ),
      headlineMedium: TextStyle(
        fontSize: 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.7,
        height: 1.15,
        color: scheme.onSurface,
      ),
      headlineSmall: TextStyle(
        fontSize: 21,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.4,
        height: 1.2,
        color: scheme.onSurface,
      ),
      titleLarge: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: scheme.onSurface,
      ),
      titleMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: scheme.onSurface,
      ),
      titleSmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: scheme.onSurface,
      ),
      bodyLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: scheme.onSurface,
      ),
      bodyMedium: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: mutedInk,
      ),
      bodySmall: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: mutedInk,
        fontFeatures: tabular,
      ),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: scheme.onSurface,
      ),
      labelMedium: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
        color: mutedInk,
        fontFeatures: tabular,
      ),
      labelSmall: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.8,
        color: mutedInk,
        fontFeatures: tabular,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      textTheme: textTheme,
      splashFactory: InkSparkle.splashFactory,
      dividerTheme: DividerThemeData(
        color: borderColor,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBg,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          systemNavigationBarColor: scaffoldBg,
          systemNavigationBarIconBrightness:
              isDark ? Brightness.light : Brightness.dark,
        ),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MonoRadius.lg),
          side: BorderSide(color: borderColor, width: 1),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scaffoldBg,
        elevation: 0,
        height: 68,
        indicatorColor: scheme.primary,
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MonoRadius.pill),
        ),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return IconThemeData(color: scheme.onPrimary, size: 22);
          }
          return IconThemeData(color: mutedInk, size: 22);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? scheme.onSurface
                : mutedInk,
            letterSpacing: 0.1,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(0, 50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MonoRadius.pill),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: scheme.onSurface,
          minimumSize: const Size(0, 48),
          side: BorderSide(color: borderColor, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MonoRadius.pill),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.onSurface,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? MonoColors.darkSurfaceElevated : MonoColors.lightSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MonoRadius.md),
          borderSide: BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MonoRadius.md),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(MonoRadius.md),
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        hintStyle: TextStyle(color: mutedInk, fontSize: 14),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.onPrimary;
          return mutedInk;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return isDark ? MonoColors.darkSurfaceMuted : MonoColors.lightSurfaceMuted;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return borderColor;
        }),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: isDark ? MonoColors.darkSurface : MonoColors.lightBackground,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(MonoRadius.xl)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: isDark ? MonoColors.darkSurface : MonoColors.lightBackground,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MonoRadius.xl),
          side: BorderSide(color: borderColor),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: scheme.primary,
        contentTextStyle: TextStyle(
          color: scheme.onPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MonoRadius.md),
        ),
      ),
    );
  }
}

/// Convenience extension for accessing monochrome hairline border and surface tokens.
extension MonoThemeContext on BuildContext {
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  Color get monoBorder =>
      isDarkMode ? MonoColors.darkBorder : MonoColors.lightBorder;
  Color get monoBorderStrong =>
      isDarkMode ? MonoColors.darkBorderStrong : MonoColors.lightBorderStrong;
  Color get monoSurface =>
      isDarkMode ? MonoColors.darkSurface : MonoColors.lightSurface;
  Color get monoSurfaceElevated => isDarkMode
      ? MonoColors.darkSurfaceElevated
      : MonoColors.lightSurfaceElevated;
  Color get monoSurfaceMuted =>
      isDarkMode ? MonoColors.darkSurfaceMuted : MonoColors.lightSurfaceMuted;
  Color get monoInk =>
      isDarkMode ? MonoColors.darkInk : MonoColors.lightInk;
  Color get monoInkSecondary =>
      isDarkMode ? MonoColors.darkInkSecondary : MonoColors.lightInkSecondary;
  Color get monoInkMuted =>
      isDarkMode ? MonoColors.darkInkMuted : MonoColors.lightInkMuted;
  Color get monoBg =>
      isDarkMode ? MonoColors.darkBackground : MonoColors.lightBackground;
}
