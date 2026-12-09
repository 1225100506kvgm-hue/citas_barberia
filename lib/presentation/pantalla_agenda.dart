import 'package:flutter/material.dart';

import '../logica/resultado_cancelacion.dart';
import '../logica/resultado_cita.dart';
import '../logica/servicio_agenda.dart';
import '../modelos/cita.dart';
import '../modelos/servicio.dart';
import 'formato.dart';
import 'tema.dart';

/// Perfil de cliente: reserva sus citas y ve solo las suyas.
class PantallaCliente extends StatefulWidget {
  final ServicioAgenda agenda;

  const PantallaCliente({super.key, required this.agenda});

  @override
  State<PantallaCliente> createState() => _PantallaClienteState();
}

class _PantallaClienteState extends State<PantallaCliente> {
  static const _iconos = {
    'Corte': Icons.content_cut,
    'Barba': Icons.face,
    'Ceja': Icons.remove_red_eye,
    'Tinte': Icons.color_lens,
  };

  final _nombre = TextEditingController();
  final Set<Servicio> _elegidos = {};
  String? _cliente;
  int? _inicio;
  DateTime _fecha = soloDia(DateTime.now());
  int _seccion = 0;

  int get _duracion => _elegidos.fold(0, (suma, s) => suma + s.duracion);

  @override
  void dispose() {
    _nombre.dispose();
    super.dispose();
  }

  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating),
      );
  }

  List<int> get _libres => widget.agenda.horasDisponibles(
        _fecha,
        _duracion == 0 ? 15 : _duracion,
        ahora: DateTime.now(),
      );

  void _entrar() {
    final nombre = _nombre.text.trim();
    if (nombre.isEmpty) {
      _avisar('Escribe tu nombre');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _cliente = nombre);
  }

  void _alternar(Servicio servicio) {
    setState(() {
      if (!_elegidos.remove(servicio)) _elegidos.add(servicio);
      if (!_libres.contains(_inicio)) _inicio = null;
    });
  }

  void _reservar() {
    final inicio = _inicio!;
    final resultado = widget.agenda.agendar(
      _cliente!,
      inicio,
      _elegidos.toList(),
      fecha: _fecha,
      ahora: DateTime.now(),
    );
    if (resultado != ResultadoCita.agendada) {
      _avisar(switch (resultado) {
        ResultadoCita.nombreVacio => 'Escribe tu nombre',
        ResultadoCita.sinServicios => 'Elige al menos un servicio',
        ResultadoCita.fueraDeHorario => 'A esa hora está cerrado',
        ResultadoCita.horarioCerrado => 'El barbero cerró ese horario',
        ResultadoCita.fechaPasada => 'Esa hora ya pasó',
        _ => 'Ese horario ya está ocupado',
      });
      return;
    }
    setState(() {
      _elegidos.clear();
      _inicio = null;
      _seccion = 1;
    });
    _avisar(
      '¡Listo! Te esperamos el ${formatoFecha(_fecha)} '
      'a las ${formatoHora(inicio)}',
    );
  }

  Future<void> _cancelar(Cita cita) async {
    final seguro = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: const Text('¿Cancelar tu cita?'),
        content: Text(
          'La cita del ${formatoFecha(cita.fecha)} '
          'a las ${formatoHora(cita.inicio)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );
    if (seguro != true || !mounted) return;

    final hoy = DateTime.now();
    final resultado = widget.agenda
        .cancelar(cita.id, hoy.hour * 60 + hoy.minute, hoy: hoy);
    setState(() {});
    _avisar(switch (resultado) {
      ResultadoCancelacion.cancelada => 'Cita cancelada',
      ResultadoCancelacion.citaNoExiste => 'Esa cita no existe',
      ResultadoCancelacion.muyTarde =>
        'Solo se puede cancelar 60 minutos antes',
      ResultadoCancelacion.yaAtendida => 'Esa cita ya se atendió',
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cliente == null) return _bienvenida();

    return Scaffold(
      appBar: AppBar(title: Text('Hola, $_cliente')),
      body: _seccion == 0 ? _reserva() : _misCitas(),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_seccion == 0) _resumen(),
          NavigationBar(
            backgroundColor: superficie,
            selectedIndex: _seccion,
            onDestinationSelected: (i) => setState(() => _seccion = i),
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.add_circle_outline),
                label: 'Reservar',
              ),
              NavigationDestination(
                icon: Icon(Icons.event),
                label: 'Mis citas',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bienvenida() {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const CircleAvatar(
            radius: 48,
            backgroundColor: superficie,
            child: Icon(Icons.person, size: 52, color: dorado),
          ),
          const SizedBox(height: 24),
          const Text(
            '¿Cómo te llamas?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _nombre,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(hintText: 'Tu nombre'),
            onSubmitted: (_) => _entrar(),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: _entrar, child: const Text('Continuar')),
        ],
      ),
    );
  }

  Widget _titulo(String texto) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          texto,
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
        ),
      );

  Widget _reserva() {
    final libres = _libres;
    final hoy = soloDia(DateTime.now());
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _titulo('Elige tu servicio'),
        if (widget.agenda.catalogo.isEmpty)
          const Text('Por ahora no hay servicios disponibles'),
        LayoutBuilder(
          builder: (context, limites) => Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final s in widget.agenda.catalogo)
                SizedBox(
                  width: (limites.maxWidth - 12) / 2,
                  child: _tarjetaServicio(s),
                ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        _titulo('Elige el día'),
        Container(
          decoration: cajaOscura(),
          child: CalendarDatePicker(
            initialDate: _fecha,
            firstDate: hoy,
            lastDate: hoy.add(const Duration(days: 90)),
            onDateChanged: (fecha) => setState(() {
              _fecha = soloDia(fecha);
              _inicio = null;
            }),
          ),
        ),
        const SizedBox(height: 24),
        _titulo('Elige la hora · ${formatoFecha(_fecha)}'),
        if (libres.isEmpty)
          const Text(
            'No hay horas libres ese día, elige otro',
            style: TextStyle(color: textoSuave),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          children: [
            for (final m in libres)
              ChoiceChip(
                label: Text(formatoHora(m)),
                showCheckmark: false,
                selectedColor: dorado,
                labelStyle: TextStyle(
                  color: _inicio == m ? Colors.black : null,
                ),
                selected: _inicio == m,
                onSelected: (_) => setState(() => _inicio = m),
              ),
          ],
        ),
      ],
    );
  }

  Widget _tarjetaServicio(Servicio servicio) {
    final elegido = _elegidos.contains(servicio);
    return GestureDetector(
      onTap: () => _alternar(servicio),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        padding: const EdgeInsets.all(16),
        decoration: cajaOscura(resaltada: elegido),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _iconos[servicio.nombre] ?? Icons.spa,
                  color: dorado,
                  size: 30,
                ),
                const Spacer(),
                Icon(
                  elegido ? Icons.check_circle : Icons.circle_outlined,
                  color: elegido ? dorado : Colors.white24,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              servicio.nombre,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              '${servicio.duracion} min',
              style: const TextStyle(color: textoSuave),
            ),
            const SizedBox(height: 6),
            Text(
              '\$${servicio.precio}',
              style: const TextStyle(fontSize: 18, color: dorado),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resumen() {
    final listo = _elegidos.isNotEmpty && _inicio != null;
    final total = widget.agenda.calcularTotal(_elegidos.toList());
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
      color: superficie,
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '\$$total',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _elegidos.length >= 3
                      ? '$_duracion min · 10% de descuento'
                      : listo
                          ? '$_duracion min · ${formatoFecha(_fecha)} '
                              '${formatoHora(_inicio!)}'
                          : 'Elige servicio y hora',
                  style: const TextStyle(color: textoSuave),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: listo ? _reservar : null,
            child: const Text('Reservar'),
          ),
        ],
      ),
    );
  }

  Widget _misCitas() {
    final mias = widget.agenda.citas
        .where((c) => c.cliente.toLowerCase() == _cliente!.toLowerCase())
        .toList()
      ..sort((a, b) {
        final porFecha = a.fecha.compareTo(b.fecha);
        return porFecha != 0 ? porFecha : a.inicio.compareTo(b.inicio);
      });

    if (mias.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_available, size: 72, color: Colors.white24),
            SizedBox(height: 12),
            Text('Todavía no tienes citas'),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final cita in mias)
          Container(
            key: ValueKey(cita.id),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: cajaOscura(),
            child: Row(
              children: [
                Text(
                  formatoHora(cita.inicio),
                  style: const TextStyle(
                    fontSize: 22,
                    color: dorado,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(formatoFecha(cita.fecha)),
                      Text(cita.servicios.map((s) => s.nombre).join(', ')),
                      Text(
                        '\$${widget.agenda.calcularTotal(cita.servicios)}',
                        style: const TextStyle(color: textoSuave),
                      ),
                    ],
                  ),
                ),
                if (cita.estado == EstadoCita.atendida)
                  const Icon(Icons.check_circle, color: Colors.greenAccent)
                else
                  TextButton(
                    onPressed: () => _cancelar(cita),
                    child: const Text('Cancelar'),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
