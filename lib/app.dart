import 'package:flutter/material.dart';

import 'pages/portfolio_page.dart';
import 'theme/app_theme.dart';

class PortfolioApp extends StatefulWidget {
  const PortfolioApp({super.key});
  @override
  State<PortfolioApp> createState() => _PortfolioAppState();
}

class _PortfolioAppState extends State<PortfolioApp> {
  bool night = true;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'João Carlos · Portfólio',
    debugShowCheckedModeBanner: false,
    themeMode: night ? ThemeMode.dark : ThemeMode.light,
    theme: gameTheme(Brightness.light),
    darkTheme: gameTheme(Brightness.dark),
    home: PortfolioPage(onToggleTheme: () => setState(() => night = !night)),
  );
}
