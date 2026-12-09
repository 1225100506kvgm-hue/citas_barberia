import 'servicio.dart';

enum EstadoCita { pendiente, atendida }

class Cita {
  final int id;
  final String cliente;
  final DateTime fecha;
  final int inicio; // minutos desde las 00:00
  final List<Servicio> servicios;
  EstadoCita estado = EstadoCita.pendiente;

  Cita({
    required this.id,
    required this.cliente,
    required this.fecha,
    required this.inicio,
    required this.servicios,
  });

  int get fin => inicio + servicios.fold(0, (suma, s) => suma + s.duracion);
}
