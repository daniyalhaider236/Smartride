import 'package:flutter/material.dart';

import 'tokens.g.dart';

/// Builds Material themes from design tokens (FDR-0002 colours; FDR-0003 proposal: one light and one dark
/// appearance for every role, chosen in Settings).
abstract final class AppTheme {
  static ThemeData light() => _build(Tokens.rider, Brightness.light);
  static ThemeData dark() => _build(Tokens.driverNight, Brightness.dark);

  static TextStyle _t(TokenType t, Color color) => TextStyle(
        fontFamily: Tokens.fontFamily,
        fontSize: t.size,
        height: t.line / t.size,
        fontWeight: FontWeight.values.firstWhere((w) => w.value == t.weight),
        letterSpacing: t.tracking * t.size,
        color: color,
      );

  static ThemeData _build(TokenColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.primary,
      onPrimary: c.onPrimary,
      secondary: c.primary,
      onSecondary: c.onPrimary,
      error: c.sos,
      onError: c.onSos,
      surface: c.card,
      onSurface: c.text,
      onSurfaceVariant: c.textMuted,
      outline: c.border,
      outlineVariant: c.border,
      scrim: c.scrim,
    );
    final text = TextTheme(
      displayLarge: _t(TypeTokens.display, c.text),
      headlineMedium: _t(TypeTokens.title, c.text),
      titleMedium: _t(TypeTokens.heading, c.text),
      bodyLarge: _t(TypeTokens.body, c.text),
      bodyMedium: _t(TypeTokens.body, c.text),
      labelLarge: _t(TypeTokens.label, c.text),
      bodySmall: _t(TypeTokens.caption, c.textMuted),
      labelSmall: _t(TypeTokens.tiny, c.textMuted),
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(Tokens.radiusInner),
      borderSide: BorderSide(color: c.border, width: Tokens.borderControl),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.canvas,
      fontFamily: Tokens.fontFamily,
      textTheme: text,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      extensions: [AppColors(c)],
      cardTheme: CardThemeData(
        color: c.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Tokens.radiusCard),
          side: BorderSide(color: c.border, width: Tokens.borderHairline),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: Tokens.spaceLg, vertical: Tokens.spaceLg),
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: fieldBorder.copyWith(
          borderSide: BorderSide(color: c.focusRing, width: Tokens.borderFocus),
        ),
        errorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.sos, width: Tokens.borderControl)),
        focusedErrorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: c.sos, width: Tokens.borderFocus)),
        labelStyle: _t(TypeTokens.caption, c.textMuted),
        hintStyle: _t(TypeTokens.body, c.textMuted),
        errorStyle: _t(TypeTokens.caption, c.sos),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: c.canvas,
        foregroundColor: c.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: _t(TypeTokens.heading, c.text),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.card,
        height: Tokens.sizeNavBar,
        indicatorColor: c.successSurface,
        labelTextStyle: WidgetStatePropertyAll(_t(TypeTokens.tiny, c.text)),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? c.primary : c.textMuted),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: c.text,
        contentTextStyle: _t(TypeTokens.body, c.canvas),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tokens.radiusInner)),
      ),
      drawerTheme: DrawerThemeData(
        backgroundColor: c.canvas,
        width: 320,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.horizontal(left: Radius.circular(Tokens.radiusSheet)),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStatePropertyAll(_t(TypeTokens.label, c.text)),
          side: WidgetStatePropertyAll(BorderSide(color: c.border, width: Tokens.borderControl)),
          backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? c.primary : c.card),
          foregroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.selected) ? c.onPrimary : c.text),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.border, thickness: Tokens.borderHairline),
      progressIndicatorTheme: ProgressIndicatorThemeData(color: c.primary),
    );
  }
}

/// Gives widgets direct access to the full token colour set, including
/// colours Material has no slot for (success, warning, women-only, SOS).
class AppColors extends ThemeExtension<AppColors> {
  const AppColors(this.c);
  final TokenColors c;

  static TokenColors of(BuildContext context) => Theme.of(context).extension<AppColors>()!.c;

  @override
  AppColors copyWith({TokenColors? c}) => AppColors(c ?? this.c);

  @override
  AppColors lerp(AppColors? other, double t) => t < 0.5 ? this : (other ?? this);
}
