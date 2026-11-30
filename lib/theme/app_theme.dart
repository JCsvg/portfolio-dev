import 'package:flutter/material.dart';

/// Tokens de cor compartilhados entre os temas escuro e claro.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.accentSoft,
    required this.accentSecondary,
    required this.codeBg,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color accentSoft;
  final Color accentSecondary;
  final Color codeBg;

  static const AppPalette darkPalette = AppPalette(
    background: Color(0xFF101114),
    surface: Color(0xFF18191E),
    surfaceElevated: Color(0xFF202127),
    border: Color(0xFF32333A),
    textPrimary: Color(0xFFF7F5EF),
    textSecondary: Color(0xFFC2C1C8),
    textMuted: Color(0xFF96959E),
    accent: Color(0xFF74B5FF),
    accentSoft: Color(0x2474B5FF),
    accentSecondary: Color(0xFF54A7E8),
    codeBg: Color(0xFF0D1117),
  );

  static const AppPalette lightPalette = AppPalette(
    background: Color(0xFFF8F7F3),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFEEEDF1),
    border: Color(0xFFD6D4DC),
    textPrimary: Color(0xFF1D1B26),
    textSecondary: Color(0xFF504E59),
    textMuted: Color(0xFF64616D),
    accent: Color(0xFF155AB1),
    accentSoft: Color(0x1A155AB1),
    accentSecondary: Color(0xFF236DA8),
    codeBg: Color(0xFF1D1B26),
  );

  static AppPalette of(BuildContext context) {
    return Theme.of(context).extension<AppPalette>() ?? darkPalette;
  }

  @override
  AppPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? accentSoft,
    Color? accentSecondary,
    Color? codeBg,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      accentSoft: accentSoft ?? this.accentSoft,
      accentSecondary: accentSecondary ?? this.accentSecondary,
      codeBg: codeBg ?? this.codeBg,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentSoft: Color.lerp(accentSoft, other.accentSoft, t)!,
      accentSecondary: Color.lerp(accentSecondary, other.accentSecondary, t)!,
      codeBg: Color.lerp(codeBg, other.codeBg, t)!,
    );
  }
}

/// Seleciona as fontes incluídas no aplicativo ou as fontes padrão.
/// Em testes automatizados fica desativado para evitar requisições HTTP.
@immutable
class FontFlagExtension extends ThemeExtension<FontFlagExtension> {
  const FontFlagExtension({required this.useGoogleFonts});

  final bool useGoogleFonts;

  @override
  FontFlagExtension copyWith({bool? useGoogleFonts}) {
    return FontFlagExtension(
      useGoogleFonts: useGoogleFonts ?? this.useGoogleFonts,
    );
  }

  @override
  FontFlagExtension lerp(ThemeExtension<FontFlagExtension>? other, double t) {
    if (other is! FontFlagExtension) return this;
    return t < 0.5 ? this : other;
  }
}

/// Helper para estilos monoespaçados consistentes com fallback offline.
class AppTypography {
  const AppTypography._();

  static TextStyle mono(
    BuildContext context, {
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    final flag = Theme.of(context).extension<FontFlagExtension>();
    final useGoogle = flag?.useGoogleFonts ?? true;
    final palette = AppPalette.of(context);
    final resolvedColor = color ?? palette.textPrimary;

    return TextStyle(
      fontFamily: useGoogle ? 'IBM Plex Mono' : 'monospace',
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: resolvedColor,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}

/// Temas claro e escuro da aplicação.
class AppTheme {
  const AppTheme._();

  static ThemeData dark({bool useGoogleFonts = true}) {
    return _buildTheme(
      brightness: Brightness.dark,
      palette: AppPalette.darkPalette,
      useGoogleFonts: useGoogleFonts,
    );
  }

  static ThemeData light({bool useGoogleFonts = true}) {
    return _buildTheme(
      brightness: Brightness.light,
      palette: AppPalette.lightPalette,
      useGoogleFonts: useGoogleFonts,
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppPalette palette,
    required bool useGoogleFonts,
  }) {
    final baseScheme = ColorScheme.fromSeed(
      seedColor: palette.accent,
      brightness: brightness,
      surface: palette.surface,
      primary: palette.accent,
      secondary: palette.accentSecondary,
    );

    final baseText = ThemeData(brightness: brightness).textTheme;
    final themedText = useGoogleFonts
        ? baseText.apply(fontFamily: 'DM Sans')
        : baseText;

    final appliedText = themedText.apply(
      bodyColor: palette.textPrimary,
      displayColor: palette.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: palette.background,
      cardColor: palette.surface,
      dividerColor: palette.border,
      textTheme: appliedText,
      iconTheme: IconThemeData(color: palette.textSecondary, size: 20),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.surfaceElevated,
        contentTextStyle: appliedText.bodyMedium?.copyWith(
          color: palette.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.border),
        ),
      ),
      extensions: [
        palette,
        FontFlagExtension(useGoogleFonts: useGoogleFonts),
      ],
    );
  }
}
