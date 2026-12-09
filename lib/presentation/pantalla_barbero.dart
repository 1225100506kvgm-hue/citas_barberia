import 'package:flutter/material.dart';

import '../logica/servicio_agenda.dart';
import '../modelos/cita.dart';
import 'formato.dart';
import 'horario_barbero.dart';
import 'servicios_barbero.dart';
import 'tema.dart';

/// Perfil de barbero: citas por día, servicios, precios y horario.
class PantallaBarbero extends StatefulWidget {
  final ServicioAgenda agenda;

  const PantallaBarbero({super.key, required this.agenda});

  @override
  State<PantallaBarbero> createState() => _PantallaBarberoState();
}

class _PantallaBarberoState extends State<PantallaBarbero> {
  int _seccion = 0;
  DateTime _fecha = soloDia(DateTime.now());

  Future<void> _elegirFecha() async {
    final hoy = soloDia(DateTime.now());
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha,
      firstDate: hoy.subtract(const Duration(days: 90)),
      lastDate: hoy.add(const Duration(days: 90)),
    );
    if (elegida != null && mounted) {
      setState(() => _fecha = soloDia(elegida));
    }
  }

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
          Text(
            'Corte del ${formatoFecha(_fecha)}',
            style: const TextStyle(color: Colors.black87),
          ),
          TweenAnimationBuilder<double>(
            tween: Tween(
              end: widget.agenda.corteDelDia(fecha: _fecha).toDouble(),
            ),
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
          if (!atendida && !cita.fecha.isAfter(DateTime.now()))
            FilledButton(
              onPressed: () =>
                  setState(() => widget.agenda.marcarAtendida(cita.id)),
              child: const Text('Atender'),
            ),
        ],
      ),
    );
  }

  Widget _citas() {
    final citas = widget.agenda.citasDel(_fecha);
    final atendidas =
        citas.where((c) => c.estado == EstadoCita.atendida).length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        OutlinedButton.icon(
          onPressed: _elegirFecha,
          icon: const Icon(Icons.calendar_month),
          label: Text('Día: ${formatoFecha(_fecha)}'),
        ),
        const SizedBox(height: 12),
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
          'Citas del día',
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
                Text('No hay citas ese día'),
              ],
            ),
          ),
        for (final cita in citas) _tarjetaCita(cita),
      ],
    );
  }

  Widget _proximas() {
    final futuras = widget.agenda.citasFuturas(DateTime.now());

    if (futuras.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_available, size: 72, color: Colors.white24),
            SizedBox(height: 12),
            Text('No hay citas para los siguientes días'),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (var i = 0; i < futuras.length; i++) ...[
          // El título del día solo va antes de su primera cita
          if (i == 0 || futuras[i].fecha != futuras[i - 1].fecha)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 12),
              child: Text(
                formatoFecha(futuras[i].fecha),
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          _tarjetaCita(futuras[i]),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          ['Mi agenda', 'Próximas citas', 'Servicios', 'Horario'][_seccion],
        ),
      ),
      body: switch (_seccion) {
        0 => _citas(),
        1 => _proximas(),
        2 => ServiciosBarbero(agenda: widget.agenda),
        _ => HorarioBarbero(agenda: widget.agenda),
      },
      bottomNavigationBar: NavigationBar(
        backgroundColor: superficie,
        selectedIndex: _seccion,
        onDestinationSelected: (i) => setState(() => _seccion = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.event), label: 'Citas'),
          NavigationDestination(
            icon: Icon(Icons.upcoming),
            label: 'Próximas',
          ),
          NavigationDestination(
            icon: Icon(Icons.content_cut),
            label: 'Servicios',
          ),
          NavigationDestination(
            icon: Icon(Icons.schedule),
            label: 'Horario',
          ),
        ],
      ),
    );
  }
}
