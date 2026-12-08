import 'package:flutter/material.dart';

import '../logica/servicio_agenda.dart';
import '../modelos/cita.dart';
import 'formato.dart';
import 'tema.dart';

/// Perfil de barbero: ve todas las citas, las atiende y ve el corte.
class PantallaBarbero extends StatefulWidget {
  final ServicioAgenda agenda;

  const PantallaBarbero({super.key, required this.agenda});

  @override
  State<PantallaBarbero> createState() => _PantallaBarberoState();
}

class _PantallaBarberoState extends State<PantallaBarbero> {
  Widget _dato(IconData icono, String titulo, int valor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: cajaOscura(),
        child: Row(
          children: [
            Icon(icono, color: dorado),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$valor',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(titulo, style: const TextStyle(color: textoSuave)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _corte() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFFE8BF6A), Color(0xFFB8842F)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Corte del día', style: TextStyle(color: Colors.black87)),
          TweenAnimationBuilder<double>(
            tween: Tween(end: widget.agenda.corteDelDia().toDouble()),
            duration: const Duration(milliseconds: 600),
            builder: (context, valor, _) => Text(
              '\$${valor.round()}',
              style: const TextStyle(
                fontSize: 40,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaCita(Cita cita) {
    final atendida = cita.estado == EstadoCita.atendida;
    return AnimatedContainer(
      key: ValueKey(cita.id),
      duration: const Duration(milliseconds: 400),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: cajaOscura(),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: atendida ? Colors.green : dorado,
            foregroundColor: Colors.black,
            child: atendida
                ? const Icon(Icons.check)
                : Text(cita.cliente.trim()[0].toUpperCase()),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cita.cliente,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${formatoHora(cita.inicio)} - ${formatoHora(cita.fin)}',
                  style: const TextStyle(color: dorado),
                ),
                Text(
                  '${cita.servicios.map((s) => s.nombre).join(', ')} · '
                  '\$${widget.agenda.calcularTotal(cita.servicios)}',
                  style: const TextStyle(color: textoSuave),
                ),
              ],
            ),
          ),
          if (!atendida)
            FilledButton(
              onPressed: () =>
                  setState(() => widget.agenda.marcarAtendida(cita.id)),
              child: const Text('Atender'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final citas = [...widget.agenda.citas]
      ..sort((a, b) => a.inicio.compareTo(b.inicio));
    final atendidas =
        citas.where((c) => c.estado == EstadoCita.atendida).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi día')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _corte(),
          const SizedBox(height: 12),
          Row(
            children: [
              _dato(Icons.schedule, 'Pendientes', citas.length - atendidas),
              const SizedBox(width: 12),
              _dato(Icons.done_all, 'Atendidas', atendidas),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Citas de hoy',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (citas.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(Icons.event_busy, size: 64, color: Colors.white24),
                  SizedBox(height: 12),
                  Text('Aún no hay citas'),
                ],
              ),
            ),
          for (final cita in citas) _tarjetaCita(cita),
        ],
      ),
    );
  }
}
