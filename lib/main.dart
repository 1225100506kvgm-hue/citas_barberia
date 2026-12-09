import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'presentation/pantalla_splash.dart';
import 'presentation/tema.dart';

void main() => runApp(const BarberiaApp());

class BarberiaApp extends StatelessWidget {
  const BarberiaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Citas Barbería',
      debugShowCheckedModeBanner: false,
      theme: temaBarberia(),
      // Calendario y relojes en español
      locale: const Locale('es', 'MX'),
      supportedLocales: const [Locale('es', 'MX')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: const PantallaSplash(),
    );
  }
}
