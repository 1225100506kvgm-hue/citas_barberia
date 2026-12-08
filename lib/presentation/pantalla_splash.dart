import 'dart:async';

import 'package:flutter/material.dart';

import 'pantalla_perfiles.dart';
import 'tema.dart';

class PantallaSplash extends StatefulWidget {
  const PantallaSplash({super.key});

  @override
  State<PantallaSplash> createState() => _PantallaSplashState();
}

class _PantallaSplashState extends State<PantallaSplash> {
  Timer? _espera;

  @override
  void initState() {
    super.initState();
    _espera = Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 600),
          pageBuilder: (_, _, _) => const PantallaPerfiles(),
          transitionsBuilder: (_, animacion, _, pantalla) =>
              FadeTransition(opacity: animacion, child: pantalla),
        ),
      );
    });
  }

  @override
  void dispose() {
    _espera?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1400),
          curve: Curves.easeOutBack,
          builder: (context, valor, hijo) => Opacity(
            opacity: valor.clamp(0.0, 1.0),
            child: Transform.scale(scale: valor, child: hijo),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(30),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: dorado, width: 3),
                ),
                child: const Icon(Icons.content_cut, size: 64, color: dorado),
              ),
              const SizedBox(height: 28),
              const Text(
                'BARBERÍA',
                style: TextStyle(
                  fontSize: 34,
                  letterSpacing: 8,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tu estilo, a tu hora',
                style: TextStyle(color: textoSuave, letterSpacing: 2),
              ),
              const SizedBox(height: 40),
              const SizedBox(width: 120, child: LinearProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }
}
