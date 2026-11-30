import 'package:flutter/material.dart';

import 'pages/portfolio_page.dart';
import 'theme/app_theme.dart';

/// Aplicação raiz com alternância entre tema escuro (padrão) e claro.
class PortfolioApp extends StatefulWidget {
  const PortfolioApp({
    super.key,
    this.useGoogleFonts = true,
  });

  final bool useGoogleFonts;

  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'João Carlos · Portfólio',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: AppTheme.light(useGoogleFonts: widget.useGoogleFonts),
      darkTheme: AppTheme.dark(useGoogleFonts: widget.useGoogleFonts),
      home: PortfolioPage(
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      ),
    );
  }
}
