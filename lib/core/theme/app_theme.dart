import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

/// Tema visual MoneyMate berbasis Material 3 dengan nuansa fintech modern.
class AppTheme {
  const AppTheme._();

  static Color income(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? const Color(0xff5cdbb6)
      : incomeGreen;

  static const Color brand = Color(0xFF2451DC);
  static const Color brandDark = Color(0xFF1C43BC);
  static const Color brandLight = Color(0xFF94B4FF);
  static const Color incomeGreen = Color(0xFF058360);
  static const Color expenseRose = Color(0xFFD83455);
  static const Color warningAmber = Color(0xFFD97706);
  static const Color infoSky = Color(0xFF0284C7);

  static const _pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
    },
  );

  static ThemeData get lightTheme => _build(
    brightness: Brightness.light,
    primary: brand,
    onPrimary: Colors.white,
    secondary: infoSky,
    error: expenseRose,
    background: const Color(0xFFF5F7FD),
    surface: Colors.white,
    outline: const Color(0xFFE6EAF4),
    outlineStrong: const Color(0xFFCBD5E1),
    textPrimary: const Color(0xFF142144),
    textMuted: const Color(0xFF626F8B),
    navSelected: brandDark,
  );

  static ThemeData get darkTheme => _build(
    brightness: Brightness.dark,
    primary: brandLight,
    onPrimary: const Color(0xFF112054),
    secondary: const Color(0xFF38BDF8),
    error: const Color(0xFFFB7185),
    background: const Color(0xFF0C1328),
    surface: const Color(0xFF17213B),
    outline: const Color(0xFF293758),
    outlineStrong: const Color(0xFF475569),
    textPrimary: const Color(0xFFF8FAFC),
    textMuted: const Color(0xFFA7B4D2),
    navSelected: brandLight,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color primary,
    required Color onPrimary,
    required Color secondary,
    required Color error,
    required Color background,
    required Color surface,
    required Color outline,
    required Color outlineStrong,
    required Color textPrimary,
    required Color textMuted,
    required Color navSelected,
  }) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme.fromSeed(
      seedColor: brand,
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      secondary: secondary,
      error: error,
      surface: surface,
      onSurface: textPrimary,
      onSurfaceVariant: textMuted,
      outlineVariant: outline,
      secondaryContainer: isDark
          ? const Color(0xFF233966)
          : const Color(0xFFE9EFFF),
      onSecondaryContainer: primary,
    );

    final base = ThemeData(
      brightness: brightness,
      useMaterial3: true,
      fontFamily: 'PlusJakartaSans',
    );
    final textTheme = base.textTheme
        .apply(bodyColor: textPrimary, displayColor: textPrimary)
        .copyWith(
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
            color: textPrimary,
          ),
          headlineSmall: base.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            color: textPrimary,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: textPrimary,
          ),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.1,
            color: textPrimary,
          ),
          bodySmall: base.textTheme.bodySmall?.copyWith(color: textMuted),
        );

    final roundedShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    OutlineInputBorder inputBorder(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      fontFamily: 'PlusJakartaSans',
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: background,
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: _pageTransitions,
      dividerTheme: DividerThemeData(color: outline, space: 1, thickness: 1),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        foregroundColor: textPrimary,
        titleTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: textPrimary,
          letterSpacing: -0.5,
        ),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        subtitleTextStyle: textTheme.bodySmall,
        iconColor: textMuted,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: surface,
        surfaceTintColor: Colors.transparent,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: outline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        hintStyle: TextStyle(color: textMuted.withValues(alpha: 0.8)),
        prefixIconColor: textMuted,
        suffixIconColor: textMuted,
        border: inputBorder(outlineStrong),
        enabledBorder: inputBorder(outline),
        focusedBorder: inputBorder(primary, 1.8),
        errorBorder: inputBorder(error),
        focusedErrorBorder: inputBorder(error, 1.8),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: onPrimary,
          minimumSize: const Size(0, 52),
          elevation: 0,
          shape: roundedShape,
          textStyle: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 15,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textPrimary,
          minimumSize: const Size(0, 50),
          shape: roundedShape,
          side: BorderSide(color: outlineStrong),
          textStyle: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primary,
          textStyle: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: primary,
        foregroundColor: onPrimary,
        elevation: 4,
        highlightElevation: 6,
        extendedTextStyle: const TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w700,
          fontSize: 15,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? const Color(0xFFE6EAF4)
            : const Color(0xFF142144),
        contentTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          color: isDark ? const Color(0xFF142144) : Colors.white,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: outlineStrong,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        titleTextStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: textPrimary,
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        showCheckmark: false,
        selectedColor: colorScheme.secondaryContainer,
        side: BorderSide(color: outline),
        labelStyle: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: textPrimary,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(
          side: BorderSide(color: outlineStrong),
          shape: roundedShape,
          textStyle: const TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: primary,
        linearTrackColor: outline,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        elevation: 0,
        height: 68,
        surfaceTintColor: Colors.transparent,
        shadowColor: Colors.black,
        indicatorColor: primary.withValues(alpha: isDark ? 0.22 : 0.14),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
            color: isSelected ? navSelected : textMuted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected ? navSelected : textMuted,
          );
        }),
      ),
    );
  }
}
