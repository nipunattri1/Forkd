import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

/// Merge with your existing Gap if it has more sizes.
abstract final class Gap {
  static const double s = 12;
  static const double l = 18;
}

abstract final class ForkdColors {
  static const mint = Color(0xFFADEBB3); // success
  static const coral = Color(0xFFFF857A); // needs attention
  static const orchid = Color(0xFFEBAEE6); // review / merged
  static const cocoa = Color(0xFF6B403C); // brand
}

abstract final class ForkdTheme {
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final isDark = b == Brightness.dark;
    final panel = isDark ? const Color(0xFF1F1B1A) : Colors.white;
    final line = isDark ? const Color(0xFF3A3332) : const Color(0xFFE7E2E1);
    final scheme =
        ColorScheme.fromSeed(
          seedColor: ForkdColors.cocoa,
          brightness: b,
        ).copyWith(
          primary: isDark ? const Color(0xFFE5B8B2) : ForkdColors.cocoa,
          onPrimary: isDark ? const Color(0xFF3A1F1D) : Colors.white,
          secondary: ForkdColors.orchid,
          onSecondary: const Color(0xFF3A1F1D),
          tertiary: ForkdColors.coral,
          onTertiary: const Color(0xFF3A1F1D),
          surface: isDark ? const Color(0xFF151212) : const Color(0xFFFAF9F8),
          onSurface: isDark ? const Color(0xFFF1EDEC) : const Color(0xFF211B1A),
          onSurfaceVariant: isDark
              ? const Color(0xFFB5ABA9)
              : const Color(0xFF6E6463),
          outlineVariant: line,
          surfaceContainerLow: panel,
        );
    final base = ThemeData(colorScheme: scheme);

    TextStyle font(TextStyle? style, [FontWeight? weight]) =>
        GoogleFonts.ibmPlexSans(
          textStyle: style,
          fontWeight: weight,
          color: scheme.onSurface,
        );
    final t = base.textTheme;
    final text = t.copyWith(
      titleLarge: font(t.titleLarge, FontWeight.w600).copyWith(fontSize: 18),
      titleMedium: font(t.titleMedium, FontWeight.w600),
      titleSmall: font(
        t.titleSmall,
        FontWeight.w600,
      ).copyWith(fontSize: 13, height: 18 / 13),
      bodyLarge: font(t.bodyLarge),
      bodyMedium: font(t.bodyMedium),
      bodySmall: font(t.bodySmall),
      labelLarge: font(t.labelLarge, FontWeight.w500),
      labelMedium: font(t.labelMedium, FontWeight.w500),
      labelSmall: font(
        t.labelSmall,
        FontWeight.w500,
      ).copyWith(fontSize: 11, height: 14 / 11, letterSpacing: 0),
    );
    OutlineInputBorder field(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: c, width: w),
    );
    final navLabel = text.labelSmall!;

    return base.copyWith(
      scaffoldBackgroundColor: scheme.surface,
      textTheme: text,
      dividerTheme: DividerThemeData(color: line, space: 1, thickness: 1),
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        toolbarHeight: 48,
        titleSpacing: Gap.l,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        backgroundColor: panel,
        elevation: 0,
        selectedItemColor: scheme.primary,
        unselectedItemColor: scheme.onSurfaceVariant,
        selectedIconTheme: IconThemeData(
          size: 24,
          fill: 1,
          color: scheme.primary,
        ),
        unselectedIconTheme: IconThemeData(
          size: 24,
          fill: 0,
          color: scheme.onSurfaceVariant,
        ),
        selectedLabelStyle: navLabel.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: navLabel,
      ),
      chipTheme: base.chipTheme.copyWith(
        showCheckmark: false,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : line,
          ),
        ),
        color: WidgetStateProperty.resolveWith(
          (states) =>
              states.contains(WidgetState.selected) ? scheme.primary : panel,
        ),
        labelStyle: text.labelLarge!.copyWith(
          color: WidgetStateColor.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : scheme.onSurface,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: panel,
        surfaceTintColor: Colors.transparent,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: panel,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: line),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.primary,
        textColor: scheme.onPrimary,
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: panel,
        enabledBorder: field(line),
        focusedBorder: field(scheme.primary, 2),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: scheme.primary),
    );
  }
}
