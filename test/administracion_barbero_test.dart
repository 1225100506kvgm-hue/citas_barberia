import 'package:citas_barberia/logica/resultado_cancelacion.dart';
import 'package:citas_barberia/logica/resultado_cita.dart';
import 'package:citas_barberia/logica/resultado_servicio.dart';
import 'package:citas_barberia/logica/servicio_agenda.dart';
import 'package:citas_barberia/modelos/servicio.dart';
import 'package:flutter_test/flutter_test.dart';

const corte = Servicio('Corte', 120, 30);

final lunes = DateTime(2027, 1, 11);
final martes = DateTime(2027, 1, 12);

int hora(int h, [int m = 0]) => h * 60 + m;

Servicio buscar(ServicioAgenda agenda, String nombre) =>
    agenda.catalogo.firstWhere((s) => s.nombre == nombre);

void main() {
  test('R10: el barbero cambia el precio de un servicio', () {
    final agenda = ServicioAgenda();

    expect(agenda.cambiarPrecio('Corte', 150), ResultadoServicio.guardado);
    expect(buscar(agenda, 'Corte').precio, 150);
  });

  test('R10: no se acepta un precio de cero', () {
    final agenda = ServicioAgenda();

    expect(
        agenda.cambiarPrecio('Corte', 0), ResultadoServicio.precioInvalido);
    expect(buscar(agenda, 'Corte').precio, 120);
  });

  test('R10: una cita ya agendada conserva su precio', () {
    final agenda = ServicioAgenda();
    agenda.agendar('Luis', hora(11), [buscar(agenda, 'Corte')], fecha: lunes);

    agenda.cambiarPrecio('Corte', 150);

    expect(agenda.calcularTotal(agenda.citas.first.servicios), 120);
  });

  test('R11: el barbero agrega un servicio', () {
    final agenda = ServicioAgenda();

    final resultado = agenda.agregarServicio('Lavado', 60, 15);

    expect(resultado, ResultadoServicio.guardado);
    expect(buscar(agenda, 'Lavado').precio, 60);
  });

  test('R11: no se repite ni se deja vacio el nombre', () {
    final agenda = ServicioAgenda();

    expect(agenda.agregarServicio(' corte ', 60, 15),
        ResultadoServicio.nombreRepetido);
    expect(
        agenda.agregarServicio('  ', 60, 15), ResultadoServicio.nombreVacio);
    expect(agenda.catalogo.length, 4);
  });

  test('R12: el barbero elimina un servicio', () {
    final agenda = ServicioAgenda();

    expect(agenda.eliminarServicio('Tinte'), isTrue);
    expect(agenda.catalogo.any((s) => s.nombre == 'Tinte'), isFalse);
    expect(agenda.eliminarServicio('Tinte'), isFalse);
  });

  test('R13: el barbero cambia su horario de servicio', () {
    final agenda = ServicioAgenda();

    expect(agenda.configurarHorario(hora(9), hora(18)), isTrue);

    expect(agenda.agendar('Luis', hora(9), [corte], fecha: lunes),
        ResultadoCita.agendada);
    expect(agenda.agendar('Mario', hora(19), [corte], fecha: lunes),
        ResultadoCita.fueraDeHorario);
  });

  test('R13: la apertura debe ser antes del cierre', () {
    final agenda = ServicioAgenda();

    expect(agenda.configurarHorario(hora(18), hora(9)), isFalse);
    expect(agenda.apertura, hora(10));
  });

  test('R14: no se agenda en una hora cerrada', () {
    final agenda = ServicioAgenda();
    agenda.bloquear(lunes, hora(14), hora(16));

    expect(agenda.agendar('Luis', hora(15), [corte], fecha: lunes),
        ResultadoCita.horarioCerrado);
    expect(agenda.agendar('Luis', hora(15), [corte], fecha: martes),
        ResultadoCita.agendada);
  });

  test('R14: al quitar el cierre se puede agendar', () {
    final agenda = ServicioAgenda();
    agenda.bloquear(lunes, hora(14), hora(16));

    agenda.desbloquear(1);

    expect(agenda.agendar('Luis', hora(15), [corte], fecha: lunes),
        ResultadoCita.agendada);
  });

  test('R15: la misma hora se puede usar en dias distintos', () {
    final agenda = ServicioAgenda();
    agenda.agendar('Luis', hora(11), [corte], fecha: lunes);

    final resultado =
        agenda.agendar('Mario', hora(11), [corte], fecha: martes);

    expect(resultado, ResultadoCita.agendada);
    expect(agenda.citasDel(lunes).length, 1);
  });

  test('R15: no se agenda en una fecha que ya paso', () {
    final agenda = ServicioAgenda();

    final resultado = agenda.agendar('Luis', hora(11), [corte],
        fecha: lunes, ahora: martes);

    expect(resultado, ResultadoCita.fechaPasada);
  });

  test('R15: las horas disponibles quitan citas y cierres', () {
    final agenda = ServicioAgenda();
    agenda.configurarHorario(hora(10), hora(12));
    agenda.agendar('Luis', hora(10), [corte], fecha: lunes);
    agenda.bloquear(lunes, hora(11), hora(11, 30));

    expect(agenda.horasDisponibles(lunes, 30), [hora(10, 30), hora(11, 30)]);
  });

  test('R15: se cancela una cita de manana aunque hoy ya sea tarde', () {
    final agenda = ServicioAgenda();
    agenda.agendar('Luis', hora(11), [corte], fecha: martes);

    final resultado = agenda.cancelar(1, hora(19), hoy: lunes);

    expect(resultado, ResultadoCancelacion.cancelada);
  });

  test('R16: las citas futuras salen ordenadas y sin las de hoy', () {
    final agenda = ServicioAgenda();
    final miercoles = DateTime(2027, 1, 13);
    agenda.agendar('Pedro', hora(11), [corte], fecha: miercoles);
    agenda.agendar('Mario', hora(12), [corte], fecha: martes);
    agenda.agendar('Luis', hora(11), [corte], fecha: lunes);

    final futuras = agenda.citasFuturas(lunes);

    expect(futuras.map((c) => c.cliente).toList(), ['Mario', 'Pedro']);
  });
}
