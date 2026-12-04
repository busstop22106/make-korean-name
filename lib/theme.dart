import 'package:flutter/material.dart';

/// Theme 1 "night sky navy + gold" (decided 2026-11-25).
/// All colors are explicit tokens — never rely on ColorScheme.fromSeed
/// defaults for interactive widgets (AGENTS.md rule).
abstract final class AppTheme {
  static const Color bg = Color(0xFF0C1226);
  static const Color card = Color(0xFF151D38);
  static const Color gold = Color(0xFFE3B959);
  static const Color text = Color(0xFFEEF1FA);
  static const Color secondary = Color(0xFF93A0BE);
  static const Color border = Color(0xFF27335A);
  static const Color onGold = Color(0xFF131A30);

  static const double cardRadius = 24;
  static const double buttonRadius = 20;
  static const double inputRadius = 16;
  static const double chipRadius = 20;

  /// Scroll-view page padding that keeps the last content above the
  /// Android system navigation bar (gesture bar / 3-button bar).
  /// The system bottom inset is 0 in tests and on devices without a
  /// navigation bar, so this degrades to uniform padding there.
  static EdgeInsets pagePadding(BuildContext context, double value) {
    return EdgeInsets.fromLTRB(
      value,
      value,
      value,
      value + MediaQuery.paddingOf(context).bottom,
    );
  }

  static const ColorScheme colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: gold,
    onPrimary: onGold,
    primaryContainer: gold,
    onPrimaryContainer: onGold,
    secondary: gold,
    onSecondary: onGold,
    secondaryContainer: card,
    onSecondaryContainer: text,
    tertiary: gold,
    onTertiary: onGold,
    error: Color(0xFFE57373),
    onError: Color(0xFF131A30),
    surface: card,
    onSurface: text,
    surfaceContainerLowest: bg,
    surfaceContainerLow: card,
    surfaceContainer: card,
    surfaceContainerHigh: Color(0xFF1B2547),
    surfaceContainerHighest: Color(0xFF232F55),
    onSurfaceVariant: secondary,
    outline: border,
    outlineVariant: border,
    shadow: Color(0x59000000),
    scrim: Color(0x99000000),
    inverseSurface: text,
    onInverseSurface: onGold,
    inversePrimary: onGold,
    surfaceTint: gold,
  );

  static const TextTheme textTheme = TextTheme(
    displayLarge: TextStyle(color: text, fontSize: 32, fontWeight: FontWeight.w800),
    displayMedium: TextStyle(color: text, fontSize: 28, fontWeight: FontWeight.w800),
    headlineLarge: TextStyle(color: text, fontSize: 24, fontWeight: FontWeight.w700),
    headlineMedium: TextStyle(color: text, fontSize: 20, fontWeight: FontWeight.w700),
    titleLarge: TextStyle(color: text, fontSize: 18, fontWeight: FontWeight.w700),
    titleMedium: TextStyle(color: text, fontSize: 16, fontWeight: FontWeight.w600),
    titleSmall: TextStyle(color: text, fontSize: 14, fontWeight: FontWeight.w600),
    bodyLarge: TextStyle(color: text, fontSize: 16),
    bodyMedium: TextStyle(color: text, fontSize: 15),
    bodySmall: TextStyle(color: secondary, fontSize: 13),
    labelLarge: TextStyle(color: text, fontSize: 15, fontWeight: FontWeight.w700),
    labelMedium: TextStyle(color: text, fontSize: 13, fontWeight: FontWeight.w600),
    labelSmall: TextStyle(color: secondary, fontSize: 12),
  );

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: bg,
      textTheme: textTheme,
      appBarTheme: const AppBarTheme(
        backgroundColor: bg,
        foregroundColor: text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(color: text, fontSize: 20, fontWeight: FontWeight.w700),
        iconTheme: IconThemeData(color: text),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(cardRadius),
          side: const BorderSide(color: border),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: gold,
          foregroundColor: onGold,
          disabledBackgroundColor: border,
          disabledForegroundColor: secondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: gold,
          side: const BorderSide(color: gold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonRadius),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: gold,
          textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: card,
        labelStyle: const TextStyle(color: secondary),
        hintStyle: const TextStyle(color: secondary),
        contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(color: gold, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(inputRadius),
          borderSide: const BorderSide(color: Color(0xFFE57373)),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: card,
        selectedColor: gold,
        disabledColor: border,
        labelStyle: const TextStyle(color: text),
        secondaryLabelStyle: const TextStyle(color: onGold),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(chipRadius),
          side: const BorderSide(color: border),
        ),
        side: const BorderSide(color: border),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return onGold;
          return secondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return gold;
          return border;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(border),
      ),
      dialogTheme: const DialogThemeData(
        backgroundColor: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(cardRadius)),
        ),
        titleTextStyle: TextStyle(color: text, fontSize: 18, fontWeight: FontWeight.w700),
        contentTextStyle: TextStyle(color: text, fontSize: 15),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(cardRadius)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: Color(0xFF232F55),
        contentTextStyle: TextStyle(color: text),
        actionTextColor: gold,
      ),
      dividerTheme: const DividerThemeData(color: border, thickness: 1),
      progressIndicatorTheme: const ProgressIndicatorThemeData(color: gold),
    );
  }
}
