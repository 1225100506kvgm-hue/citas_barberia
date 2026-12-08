import 'package:flutter/material.dart';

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
      home: const PantallaSplash(),
    );
  }
}
