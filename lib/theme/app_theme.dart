import 'package:flutter/material.dart';

const ink = Color(0xff1d1b2e);
const selectedGold = Color(0xffffd23f);

class AppPalette {
  const AppPalette(
    this.background,
    this.surface,
    this.border,
    this.textPrimary,
    this.textSecondary,
    this.accent,
  );
  final Color background, surface, border, textPrimary, textSecondary, accent;
  static const darkPalette = AppPalette(
    Color(0xff161a33),
    Color(0xff252c56),
    Color(0xffa9b4ea),
    Color(0xfff2f4ff),
    Color(0xffc3c9ea),
    Color(0xffffb03a),
  );
  static const lightPalette = AppPalette(
    Color(0xffbfe0f5),
    Colors.white,
    ink,
    ink,
    Color(0xff47466a),
    Color(0xffb8380c),
  );
  static AppPalette of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? darkPalette
      : lightPalette;
}

ThemeData gameTheme(Brightness brightness) {
  final p = brightness == Brightness.dark
      ? AppPalette.darkPalette
      : AppPalette.lightPalette;
  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: p.background,
    colorScheme: ColorScheme.fromSeed(
      seedColor: p.accent,
      primary: p.accent,
      surface: p.surface,
      brightness: brightness,
    ),
    fontFamily: 'VT323',
    textTheme: TextTheme(
      bodyMedium: body(21, p.textPrimary),
      bodySmall: body(18, p.textSecondary),
    ),
    iconTheme: IconThemeData(color: p.textPrimary),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: p.border, width: 4),
      ),
    ),
    splashFactory: NoSplash.splashFactory,
    hoverColor: p.accent.withValues(alpha: .15),
    focusColor: p.accent.withValues(alpha: .32),
  );
}

TextStyle pixel(double size, [Color? color, double weight = 700]) => TextStyle(
  fontFamily: 'Pixelify',
  fontVariations: [FontVariation('wght', weight)],
  fontSize: size,
  height: 1.15,
  color: color,
);
TextStyle body(double size, [Color? color]) =>
    TextStyle(fontFamily: 'VT323', fontSize: size, height: 1.3, color: color);
