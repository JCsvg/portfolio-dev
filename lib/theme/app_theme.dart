import 'package:flutter/material.dart';

/// Contorno escuro e amarelo dos rótulos sobre o mapa.
const ink = Color(0xff1d1b2e);
const selectedGold = Color(0xffffd23f);

class AppPalette {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceAlt,
    required this.border,
    required this.frameEdge,
    required this.frameRing,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.onAccent,
  });
  final Color background, surface, surfaceAlt, border;

  /// Moldura de janela de jogo: contorno e anel.
  final Color frameEdge, frameRing;
  final Color textPrimary, textSecondary, accent, onAccent;
  static const darkPalette = AppPalette(
    background: Color(0xff161a33),
    surface: Color(0xff1e2344),
    surfaceAlt: Color(0xff272e59),
    border: Color(0xff323a6b),
    frameEdge: Color(0xff090b1a),
    frameRing: Color(0xff4b569f),
    textPrimary: Color(0xfff2f4ff),
    textSecondary: Color(0xffb7bee6),
    accent: Color(0xffffb03a),
    onAccent: ink,
  );
  static const lightPalette = AppPalette(
    background: Color(0xffe8f2fa),
    surface: Colors.white,
    surfaceAlt: Color(0xffeef5fc),
    border: Color(0xffcfdfec),
    frameEdge: ink,
    frameRing: Color(0xff9dbbd8),
    textPrimary: ink,
    textSecondary: Color(0xff50506b),
    accent: Color(0xffa8320a),
    onAccent: Colors.white,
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
    fontFamily: 'DMSans',
    textTheme: TextTheme(
      bodyMedium: body(16, p.textPrimary),
      bodySmall: body(14, p.textSecondary),
    ),
    iconTheme: IconThemeData(color: p.textPrimary),
    popupMenuTheme: PopupMenuThemeData(
      color: p.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: p.border, width: 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: p.surface,
      shape: RoundedRectangleBorder(
        side: BorderSide(color: p.border, width: 4),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: selectedGold,
      contentTextStyle: pixel(15, ink),
    ),
    splashFactory: NoSplash.splashFactory,
    hoverColor: p.accent.withValues(alpha: .12),
    focusColor: p.accent.withValues(alpha: .32),
  );
}

/// Títulos e botões. Na Pixelify o "f" encosta no "i" e "filme" parece "Alme",
/// por isso há espaço entre as letras e nada de ligaduras. Acima do peso 500 a
/// abertura do "C" fecha e ele vira "O".
TextStyle pixel(double size, [Color? color, double weight = 500]) => TextStyle(
  fontFamily: 'Pixelify',
  fontVariations: [FontVariation('wght', weight)],
  fontFeatures: const [
    FontFeature.disable('liga'),
    FontFeature.disable('clig'),
  ],
  letterSpacing: size * .06,
  fontSize: size,
  height: 1.15,
  color: color,
);

/// Texto corrido.
TextStyle body(double size, [Color? color]) =>
    TextStyle(fontFamily: 'DMSans', fontSize: size, height: 1.5, color: color);

/// Legendas curtas, com cara de terminal.
TextStyle mono(double size, [Color? color]) =>
    TextStyle(fontFamily: 'VT323', fontSize: size, height: 1.15, color: color);
