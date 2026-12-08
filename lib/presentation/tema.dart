import 'package:flutter/material.dart';

const dorado = Color(0xFFD9A84E);
const fondo = Color(0xFF111114);
const superficie = Color(0xFF1C1C21);
const textoSuave = Color(0xFF9E9EA8);

ThemeData temaBarberia() {
  final colores = ColorScheme.fromSeed(
    seedColor: dorado,
    brightness: Brightness.dark,
  ).copyWith(primary: dorado, onPrimary: Colors.black, surface: fondo);

  return ThemeData(
    useMaterial3: true,
    colorScheme: colores,
    scaffoldBackgroundColor: fondo,
    appBarTheme: const AppBarTheme(
      backgroundColor: fondo,
      surfaceTintColor: Colors.transparent,
      centerTitle: true,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: superficie,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
    ),
  );
}

/// Tarjeta redondeada que se usa en todas las pantallas.
BoxDecoration cajaOscura({bool resaltada = false}) => BoxDecoration(
      color: superficie,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(
        color: resaltada ? dorado : Colors.white10,
        width: resaltada ? 2 : 1,
      ),
    );
