import 'package:flutter/material.dart';

import '../logica/servicio_agenda.dart';
import 'pantalla_agenda.dart';
import 'pantalla_barbero.dart';
import 'tema.dart';

class PantallaPerfiles extends StatefulWidget {
  const PantallaPerfiles({super.key});

  @override
  State<PantallaPerfiles> createState() => _PantallaPerfilesState();
}

class _PantallaPerfilesState extends State<PantallaPerfiles> {
  // La misma agenda para los dos perfiles
  final _agenda = ServicioAgenda();

  Widget _perfil(
    IconData icono,
    String titulo,
    String descripcion,
    Widget pantalla,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => pantalla)),
          child: Ink(
            padding: const EdgeInsets.all(22),
            decoration: cajaOscura(),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: dorado,
                  child: Icon(icono, size: 32, color: Colors.black),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        titulo,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        descripcion,
                        style: const TextStyle(color: textoSuave),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios, size: 18, color: dorado),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 32),
            const Icon(Icons.content_cut, size: 44, color: dorado),
            const SizedBox(height: 16),
            const Text(
              'Bienvenido',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              '¿Cómo quieres entrar?',
              textAlign: TextAlign.center,
              style: TextStyle(color: textoSuave),
            ),
            const SizedBox(height: 36),
            _perfil(
              Icons.person,
              'Cliente',
              'Reserva tu cita',
              PantallaCliente(agenda: _agenda),
            ),
            _perfil(
              Icons.content_cut,
              'Barbero',
              'Administra tu día',
              PantallaBarbero(agenda: _agenda),
            ),
          ],
        ),
      ),
    );
  }
}
