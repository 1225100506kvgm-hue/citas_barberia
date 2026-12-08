import 'package:citas_barberia/logica/resultado_cancelacion.dart';
import 'package:citas_barberia/logica/resultado_cita.dart';
import 'package:citas_barberia/logica/servicio_agenda.dart';
import 'package:citas_barberia/modelos/servicio.dart';
import 'package:flutter_test/flutter_test.dart';

const corte = Servicio('Corte', 120, 30);
const barba = Servicio('Barba', 80, 30);
const ceja = Servicio('Ceja', 50, 15);

int hora(int h, [int m = 0]) => h * 60 + m;

void main() {
  test('R1: agendar una cita valida la guarda en la agenda', () {
    final agenda = ServicioAgenda();

    final resultado = agenda.agendar('Luis', hora(11), [corte]);

    expect(resultado, ResultadoCita.agendada);
    expect(agenda.citas.length, 1);
  });

  test('R2: no se agenda sin nombre del cliente', () {
    final agenda = ServicioAgenda();

    final resultado = agenda.agendar('   ', hora(11), [corte]);

    expect(resultado, ResultadoCita.nombreVacio);
    expect(agenda.citas, isEmpty);
  });

  test('R2: no se agenda sin servicios', () {
    final agenda = ServicioAgenda();

    final resultado = agenda.agendar('Luis', hora(11), []);

    expect(resultado, ResultadoCita.sinServicios);
  });

  test('R3: no se agenda antes de abrir', () {
    final agenda = ServicioAgenda();

    final resultado = agenda.agendar('Luis', hora(9), [corte]);

    expect(resultado, ResultadoCita.fueraDeHorario);
  });

  test('R3: la cita no puede terminar despues del cierre', () {
    final agenda = ServicioAgenda();

    final resultado = agenda.agendar('Luis', hora(19, 45), [corte]);

    expect(resultado, ResultadoCita.fueraDeHorario);
  });

  test('R4: dos citas no se pueden empalmar', () {
    final agenda = ServicioAgenda();
    agenda.agendar('Luis', hora(11), [corte]);

    final resultado = agenda.agendar('Mario', hora(11, 15), [barba]);

    expect(resultado, ResultadoCita.horarioOcupado);
    expect(agenda.citas.length, 1);
  });

  test('R4: una cita puede empezar justo cuando termina otra', () {
    final agenda = ServicioAgenda();
    agenda.agendar('Luis', hora(11), [corte]);

    final resultado = agenda.agendar('Mario', hora(11, 30), [barba]);

    expect(resultado, ResultadoCita.agendada);
  });

  test('R5: el total es la suma de los servicios', () {
    final agenda = ServicioAgenda();

    expect(agenda.calcularTotal([corte, barba]), 200);
  });

  test('R6: con 3 servicios se descuenta el 10 por ciento', () {
    final agenda = ServicioAgenda();

    expect(agenda.calcularTotal([corte, barba, ceja]), 225);
  });

  test('R7: cancelar con tiempo libera el horario', () {
    final agenda = ServicioAgenda();
    agenda.agendar('Luis', hora(15), [corte]);

    final resultado = agenda.cancelar(1, hora(13));

    expect(resultado, ResultadoCancelacion.cancelada);
    expect(agenda.agendar('Mario', hora(15), [corte]), ResultadoCita.agendada);
  });

  test('R7: no se cancela con menos de 60 minutos de anticipacion', () {
    final agenda = ServicioAgenda();
    agenda.agendar('Luis', hora(15), [corte]);

    final resultado = agenda.cancelar(1, hora(14, 30));

    expect(resultado, ResultadoCancelacion.muyTarde);
    expect(agenda.citas.length, 1);
  });

  test('R7: cancelar una cita que no existe', () {
    final agenda = ServicioAgenda();

    expect(agenda.cancelar(99, hora(10)), ResultadoCancelacion.citaNoExiste);
  });

  test('R8: el corte del dia solo suma las citas atendidas', () {
    final agenda = ServicioAgenda();
    agenda.agendar('Luis', hora(11), [corte]);
    agenda.agendar('Mario', hora(12), [barba]);

    agenda.marcarAtendida(1);

    expect(agenda.corteDelDia(), 120);
  });

  test('R8: una cita atendida ya no se puede cancelar', () {
    final agenda = ServicioAgenda();
    agenda.agendar('Luis', hora(15), [corte]);
    agenda.marcarAtendida(1);

    final resultado = agenda.cancelar(1, hora(10));

    expect(resultado, ResultadoCancelacion.yaAtendida);
  });

  test('Integracion: un dia completo en la barberia', () {
    final agenda = ServicioAgenda();

    expect(agenda.agendar('Luis', hora(10), [corte, barba, ceja]),
        ResultadoCita.agendada);
    expect(agenda.agendar('Mario', hora(10, 30), [corte]),
        ResultadoCita.horarioOcupado);
    expect(agenda.agendar('Mario', hora(12), [corte]), ResultadoCita.agendada);
    expect(agenda.agendar('Pedro', hora(17), [barba]), ResultadoCita.agendada);

    expect(agenda.cancelar(3, hora(11)), ResultadoCancelacion.cancelada);
    agenda.marcarAtendida(1);
    agenda.marcarAtendida(2);

    expect(agenda.citas.length, 2);
    expect(agenda.corteDelDia(), 345);
  });
}
