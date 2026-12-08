import '../modelos/cita.dart';
import '../modelos/servicio.dart';
import 'resultado_cancelacion.dart';
import 'resultado_cita.dart';

class ServicioAgenda {
  static const int apertura = 10 * 60;
  static const int cierre = 20 * 60;

  final List<Cita> citas = [];
  int _siguienteId = 1;

  ResultadoCita agendar(String cliente, int inicio, List<Servicio> servicios) {
    if (cliente.trim().isEmpty) return ResultadoCita.nombreVacio;
    if (servicios.isEmpty) return ResultadoCita.sinServicios;

    final fin = inicio + _duracionTotal(servicios);
    if (_estaFueraDeHorario(inicio, fin)) return ResultadoCita.fueraDeHorario;
    if (_seEmpalma(inicio, fin)) return ResultadoCita.horarioOcupado;

    citas.add(Cita(
      id: _siguienteId++,
      cliente: cliente,
      inicio: inicio,
      servicios: servicios,
    ));
    return ResultadoCita.agendada;
  }

  int calcularTotal(List<Servicio> servicios) {
    final subtotal = servicios.fold(0, (suma, s) => suma + s.precio);
    if (servicios.length >= 3) return subtotal - (subtotal * 10 ~/ 100);
    return subtotal;
  }

  ResultadoCancelacion cancelar(int id, int ahora) {
    final posicion = citas.indexWhere((c) => c.id == id);
    if (posicion == -1) return ResultadoCancelacion.citaNoExiste;
    if (citas[posicion].estado == EstadoCita.atendida) {
      return ResultadoCancelacion.yaAtendida;
    }
    if (citas[posicion].inicio - ahora < 60) {
      return ResultadoCancelacion.muyTarde;
    }

    citas.removeAt(posicion);
    return ResultadoCancelacion.cancelada;
  }

  void marcarAtendida(int id) {
    for (final cita in citas) {
      if (cita.id == id) cita.estado = EstadoCita.atendida;
    }
  }

  int corteDelDia() {
    return citas
        .where((c) => c.estado == EstadoCita.atendida)
        .fold(0, (suma, c) => suma + calcularTotal(c.servicios));
  }

  int _duracionTotal(List<Servicio> servicios) =>
      servicios.fold(0, (suma, s) => suma + s.duracion);

  bool _estaFueraDeHorario(int inicio, int fin) =>
      inicio < apertura || fin > cierre;

  bool _seEmpalma(int inicio, int fin) =>
      citas.any((c) => inicio < c.fin && fin > c.inicio);
}
