import '../modelos/bloqueo.dart';
import '../modelos/cita.dart';
import '../modelos/servicio.dart';
import 'resultado_cancelacion.dart';
import 'resultado_cita.dart';
import 'resultado_servicio.dart';

/// La fecha sin la hora, para comparar días.
DateTime soloDia(DateTime fecha) =>
    DateTime(fecha.year, fecha.month, fecha.day);

class ServicioAgenda {
  static const int intervalo = 30;

  int apertura = 10 * 60;
  int cierre = 20 * 60;

  final List<Servicio> catalogo = [
    const Servicio('Corte', 120, 30),
    const Servicio('Barba', 80, 30),
    const Servicio('Ceja', 50, 15),
    const Servicio('Tinte', 250, 60),
  ];

  final List<Cita> citas = [];
  final List<Bloqueo> bloqueos = [];
  int _siguienteId = 1;
  int _siguienteBloqueo = 1;

  // ---------- Citas ----------

  /// Si no se indica la fecha, la cita es para hoy. Con [ahora] también se
  /// rechazan las horas que ya pasaron.
  ResultadoCita agendar(
    String cliente,
    int inicio,
    List<Servicio> servicios, {
    DateTime? fecha,
    DateTime? ahora,
  }) {
    if (cliente.trim().isEmpty) return ResultadoCita.nombreVacio;
    if (servicios.isEmpty) return ResultadoCita.sinServicios;

    final dia = soloDia(fecha ?? ahora ?? DateTime.now());
    final disponibilidad =
        _revisar(dia, inicio, _duracionTotal(servicios), ahora);
    if (disponibilidad != ResultadoCita.agendada) return disponibilidad;

    citas.add(Cita(
      id: _siguienteId++,
      cliente: cliente,
      fecha: dia,
      inicio: inicio,
      servicios: List.of(servicios),
    ));
    return ResultadoCita.agendada;
  }

  /// Horas en las que cabe una cita de [duracion] minutos ese día.
  List<int> horasDisponibles(DateTime fecha, int duracion, {DateTime? ahora}) {
    final dia = soloDia(fecha);
    return [
      for (var m = apertura; m + duracion <= cierre; m += intervalo)
        if (_revisar(dia, m, duracion, ahora) == ResultadoCita.agendada) m,
    ];
  }

  List<Cita> citasDel(DateTime fecha) =>
      citas.where((c) => c.fecha == soloDia(fecha)).toList()
        ..sort((a, b) => a.inicio.compareTo(b.inicio));

  /// Citas de los días siguientes a [hoy], de la más cercana a la más lejana.
  List<Cita> citasFuturas(DateTime hoy) =>
      citas.where((c) => c.fecha.isAfter(soloDia(hoy))).toList()
        ..sort((a, b) {
          final porFecha = a.fecha.compareTo(b.fecha);
          return porFecha != 0 ? porFecha : a.inicio.compareTo(b.inicio);
        });

  int calcularTotal(List<Servicio> servicios) {
    final subtotal = servicios.fold(0, (suma, s) => suma + s.precio);
    if (servicios.length >= 3) return subtotal - (subtotal * 10 ~/ 100);
    return subtotal;
  }

  /// [ahora] son los minutos del día de [hoy].
  ResultadoCancelacion cancelar(int id, int ahora, {DateTime? hoy}) {
    final posicion = citas.indexWhere((c) => c.id == id);
    if (posicion == -1) return ResultadoCancelacion.citaNoExiste;
    final cita = citas[posicion];
    if (cita.estado == EstadoCita.atendida) {
      return ResultadoCancelacion.yaAtendida;
    }
    final dia = soloDia(hoy ?? DateTime.now());
    // En horas y redondeado, para que el cambio de horario no mueva los días
    final dias = (cita.fecha.difference(dia).inHours / 24).round();
    if (dias * 24 * 60 + cita.inicio - ahora < 60) {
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

  int corteDelDia({DateTime? fecha}) {
    return citasDel(fecha ?? DateTime.now())
        .where((c) => c.estado == EstadoCita.atendida)
        .fold(0, (suma, c) => suma + calcularTotal(c.servicios));
  }

  // ---------- Servicios ----------

  ResultadoServicio agregarServicio(String nombre, int precio, int duracion) {
    final limpio = nombre.trim();
    if (limpio.isEmpty) return ResultadoServicio.nombreVacio;
    if (catalogo.any((s) => s.nombre.toLowerCase() == limpio.toLowerCase())) {
      return ResultadoServicio.nombreRepetido;
    }
    if (precio <= 0) return ResultadoServicio.precioInvalido;
    if (duracion <= 0) return ResultadoServicio.duracionInvalida;

    catalogo.add(Servicio(limpio, precio, duracion));
    return ResultadoServicio.guardado;
  }

  /// Las citas ya agendadas conservan el precio con el que se reservaron.
  ResultadoServicio cambiarPrecio(String nombre, int precio) {
    final posicion = catalogo.indexWhere((s) => s.nombre == nombre);
    if (posicion == -1) return ResultadoServicio.noExiste;
    if (precio <= 0) return ResultadoServicio.precioInvalido;

    catalogo[posicion] =
        Servicio(nombre, precio, catalogo[posicion].duracion);
    return ResultadoServicio.guardado;
  }

  bool eliminarServicio(String nombre) {
    final antes = catalogo.length;
    catalogo.removeWhere((s) => s.nombre == nombre);
    return catalogo.length < antes;
  }

  // ---------- Horario ----------

  bool configurarHorario(int nuevaApertura, int nuevoCierre) {
    if (nuevaApertura >= nuevoCierre) return false;
    apertura = nuevaApertura;
    cierre = nuevoCierre;
    return true;
  }

  bool bloquear(DateTime fecha, int inicio, int fin) {
    if (inicio >= fin) return false;
    bloqueos.add(Bloqueo(
      id: _siguienteBloqueo++,
      fecha: soloDia(fecha),
      inicio: inicio,
      fin: fin,
    ));
    return true;
  }

  void desbloquear(int id) => bloqueos.removeWhere((b) => b.id == id);

  // ---------- Reglas ----------

  /// Devuelve [ResultadoCita.agendada] cuando el horario está libre.
  ResultadoCita _revisar(
    DateTime dia,
    int inicio,
    int duracion,
    DateTime? ahora,
  ) {
    final fin = inicio + duracion;
    if (ahora != null && _yaPaso(dia, inicio, ahora)) {
      return ResultadoCita.fechaPasada;
    }
    if (_estaFueraDeHorario(inicio, fin)) return ResultadoCita.fueraDeHorario;
    if (_estaCerrado(dia, inicio, fin)) return ResultadoCita.horarioCerrado;
    if (_seEmpalma(dia, inicio, fin)) return ResultadoCita.horarioOcupado;
    return ResultadoCita.agendada;
  }

  int _duracionTotal(List<Servicio> servicios) =>
      servicios.fold(0, (suma, s) => suma + s.duracion);

  bool _yaPaso(DateTime dia, int inicio, DateTime ahora) {
    final hoy = soloDia(ahora);
    if (dia.isBefore(hoy)) return true;
    return dia == hoy && inicio < ahora.hour * 60 + ahora.minute;
  }

  bool _estaFueraDeHorario(int inicio, int fin) =>
      inicio < apertura || fin > cierre;

  bool _estaCerrado(DateTime dia, int inicio, int fin) => bloqueos
      .any((b) => b.fecha == dia && inicio < b.fin && fin > b.inicio);

  bool _seEmpalma(DateTime dia, int inicio, int fin) =>
      citas.any((c) => c.fecha == dia && inicio < c.fin && fin > c.inicio);
}
