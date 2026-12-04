import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_tarea/modelos/estado_dispositivo.dart';
import 'package:sistema_tarea/modelos/nivel_riesgo.dart';
import 'package:sistema_tarea/modelos/verificacion_seguridad.dart';
import 'package:sistema_tarea/servicios/auditor_dispositivo.dart';

final DateTime _ahora = DateTime.utc(2026, 12, 3);

String _parcheHace(int dias) {
  return _ahora.subtract(Duration(days: dias)).toIso8601String();
}

EstadoDispositivo _estado({
  String? parche,
  bool bloqueo = true,
  bool depuracion = false,
  bool desarrollador = false,
  bool root = false,
}) {
  return EstadoDispositivo(
    versionAndroid: '14',
    parcheSeguridad: parche ?? _parcheHace(30),
    bloqueoPantalla: bloqueo,
    depuracionUsb: depuracion,
    opcionesDesarrollador: desarrollador,
    dispositivoRoot: root,
  );
}

VerificacionSeguridad _buscar(List<VerificacionSeguridad> lista, String titulo) {
  return lista.firstWhere((verificacion) => verificacion.titulo == titulo);
}

void main() {
  final auditor = AuditorDispositivo();

  List<VerificacionSeguridad> auditar(EstadoDispositivo estado) {
    return auditor.auditar(estado, ahora: _ahora);
  }

  test('un dispositivo bien configurado no tiene alertas', () {
    final verificaciones = auditar(_estado());

    expect(verificaciones, hasLength(5));
    expect(
      verificaciones.every((v) => v.nivel == NivelRiesgo.bajo),
      isTrue,
    );
  });

  test('sin bloqueo de pantalla el riesgo es alto', () {
    final verificacion = _buscar(
      auditar(_estado(bloqueo: false)),
      'Bloqueo de pantalla',
    );

    expect(verificacion.nivel, NivelRiesgo.alto);
  });

  test('root es riesgo alto', () {
    final verificacion = _buscar(auditar(_estado(root: true)), 'Acceso root');

    expect(verificacion.nivel, NivelRiesgo.alto);
  });

  test('depuración USB y opciones de desarrollador son riesgo medio', () {
    final verificaciones = auditar(
      _estado(depuracion: true, desarrollador: true),
    );

    expect(_buscar(verificaciones, 'Depuración USB').nivel, NivelRiesgo.medio);
    expect(
      _buscar(verificaciones, 'Opciones de desarrollador').nivel,
      NivelRiesgo.medio,
    );
  });

  group('parche de seguridad', () {
    const titulo = 'Actualizaciones de seguridad';

    test('respeta los umbrales de 90 y 180 días', () {
      NivelRiesgo nivelCon(int dias) {
        return _buscar(auditar(_estado(parche: _parcheHace(dias))), titulo)
            .nivel;
      }

      expect(nivelCon(90), NivelRiesgo.bajo);
      expect(nivelCon(91), NivelRiesgo.medio);
      expect(nivelCon(180), NivelRiesgo.medio);
      expect(nivelCon(181), NivelRiesgo.alto);
    });

    test('indica cuántos días han pasado', () {
      final verificacion = _buscar(
        auditar(_estado(parche: _parcheHace(200))),
        titulo,
      );

      expect(verificacion.detalle, 'Último parche hace 200 días');
    });

    test('una fecha en el futuro cuenta como cero días', () {
      final futuro = _ahora.add(const Duration(days: 10)).toIso8601String();

      final verificacion = _buscar(auditar(_estado(parche: futuro)), titulo);

      expect(verificacion.detalle, 'Último parche hace 0 días');
      expect(verificacion.nivel, NivelRiesgo.bajo);
    });

    test('una fecha ilegible es riesgo medio', () {
      final verificacion = _buscar(
        auditar(_estado(parche: 'no es fecha')),
        titulo,
      );

      expect(verificacion.nivel, NivelRiesgo.medio);
    });
  });
}
