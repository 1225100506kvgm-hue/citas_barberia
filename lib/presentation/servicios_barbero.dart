import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../logica/resultado_servicio.dart';
import '../logica/servicio_agenda.dart';
import '../modelos/servicio.dart';
import 'tema.dart';

/// El barbero agrega, cambia de precio y elimina servicios.
class ServiciosBarbero extends StatefulWidget {
  final ServicioAgenda agenda;

  const ServiciosBarbero({super.key, required this.agenda});

  @override
  State<ServiciosBarbero> createState() => _ServiciosBarberoState();
}

class _ServiciosBarberoState extends State<ServiciosBarbero> {
  void _avisar(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(texto), behavior: SnackBarBehavior.floating),
      );
  }

  String _mensaje(ResultadoServicio resultado) => switch (resultado) {
        ResultadoServicio.guardado => 'Guardado',
        ResultadoServicio.nombreVacio => 'Escribe el nombre',
        ResultadoServicio.nombreRepetido => 'Ese servicio ya existe',
        ResultadoServicio.precioInvalido => 'Escribe un precio mayor a 0',
        ResultadoServicio.duracionInvalida => 'Elige la duración',
        ResultadoServicio.noExiste => 'Ese servicio ya no existe',
      };

  /// Sin [servicio] es uno nuevo; con él solo se cambia el precio.
  Future<void> _formulario([Servicio? servicio]) async {
    var nombre = servicio?.nombre ?? '';
    var precio = servicio == null ? '' : '${servicio.precio}';
    var duracion = servicio?.duracion ?? 30;

    final guardar = await showDialog<bool>(
      context: context,
      builder: (dialogo) => StatefulBuilder(
        builder: (dialogo, actualizar) => AlertDialog(
          title: Text(
            servicio == null ? 'Nuevo servicio' : 'Precio de $nombre',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (servicio == null) ...[
                  TextFormField(
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(labelText: 'Nombre'),
                    onChanged: (v) => nombre = v,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  initialValue: precio,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Precio',
                    prefixText: '\$ ',
                  ),
                  onChanged: (v) => precio = v,
                ),
                if (servicio == null) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Text('Duración'),
                      const Spacer(),
                      DropdownButton<int>(
                        value: duracion,
                        items: [
                          for (final m in [15, 30, 45, 60, 90, 120])
                            DropdownMenuItem(value: m, child: Text('$m min')),
                        ],
                        onChanged: (m) => actualizar(() => duracion = m!),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogo, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogo, true),
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
    if (guardar != true || !mounted) return;

    final valor = int.tryParse(precio) ?? 0;
    final resultado = servicio == null
        ? widget.agenda.agregarServicio(nombre, valor, duracion)
        : widget.agenda.cambiarPrecio(servicio.nombre, valor);
    setState(() {});
    _avisar(_mensaje(resultado));
  }

  Future<void> _eliminar(Servicio servicio) async {
    final seguro = await showDialog<bool>(
      context: context,
      builder: (dialogo) => AlertDialog(
        title: Text('¿Eliminar ${servicio.nombre}?'),
        content: const Text('Las citas ya agendadas no cambian.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogo, false),
            child: const Text('No'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogo, true),
            child: const Text('Sí, eliminar'),
          ),
        ],
      ),
    );
    if (seguro != true || !mounted) return;

    setState(() => widget.agenda.eliminarServicio(servicio.nombre));
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton.icon(
          onPressed: _formulario,
          icon: const Icon(Icons.add),
          label: const Text('Agregar servicio'),
        ),
        const SizedBox(height: 16),
        for (final s in widget.agenda.catalogo)
          Container(
            key: ValueKey(s.nombre),
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            decoration: cajaOscura(),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.nombre,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${s.duracion} min',
                        style: const TextStyle(color: textoSuave),
                      ),
                    ],
                  ),
                ),
                Text(
                  '\$${s.precio}',
                  style: const TextStyle(fontSize: 18, color: dorado),
                ),
                IconButton(
                  tooltip: 'Cambiar precio',
                  onPressed: () => _formulario(s),
                  icon: const Icon(Icons.edit),
                ),
                IconButton(
                  tooltip: 'Eliminar',
                  onPressed: () => _eliminar(s),
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
