import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_tarea/modelos/aplicacion_instalada.dart';
import 'package:sistema_tarea/modelos/indicador_stalkerware.dart';
import 'package:sistema_tarea/modelos/nivel_riesgo.dart';
import 'package:sistema_tarea/servicios/base_stalkerware.dart';
import 'package:sistema_tarea/servicios/detector_stalkerware.dart';

AplicacionInstalada _app(
  String paquete, {
  bool tieneIcono = true,
  bool usaAccesibilidad = false,
  List<String> firmasSha256 = const [],
}) {
  return AplicacionInstalada(
    nombre: paquete,
    paquete: paquete,
    esSistema: false,
    origen: 'com.android.vending',
    permisos: const [],
    tieneIcono: tieneIcono,
    usaAccesibilidad: usaAccesibilidad,
    esAdministrador: false,
    firmasSha1: const [],
    firmasSha256: firmasSha256,
  );
}

BaseStalkerware _base() {
  return BaseStalkerware(const [
    IndicadorStalkerware(
      nombre: 'EspiaUno',
      tipo: 'stalkerware',
      paquetes: {'com.espia.uno'},
      certificados: {'abc123'},
      dominios: {'c2.espia.example'},
    ),
    IndicadorStalkerware(
      nombre: 'VigilaDos',
      tipo: 'watchware',
      paquetes: {'com.vigila.dos'},
      certificados: {},
      dominios: {},
    ),
  ]);
}

void main() {
  group('BaseStalkerware', () {
    test('cuenta indicadores y reúne los dominios de comando y control', () {
      final base = _base();

      expect(base.totalIndicadores, 2);
      expect(base.dominiosC2, {'c2.espia.example'});
    });

    test('busca por paquete', () {
      final base = _base();

      expect(base.buscarPorPaquete('com.espia.uno')?.nombre, 'EspiaUno');
      expect(base.buscarPorPaquete('com.otra.app'), isNull);
    });

    test('busca por certificado sin importar mayúsculas', () {
      final base = _base();

      expect(base.buscarPorCertificado(['XX', 'ABC123'])?.nombre, 'EspiaUno');
      expect(base.buscarPorCertificado(['zzz']), isNull);
    });

    test('distingue las apps de monitoreo (watchware)', () {
      final base = _base();

      expect(base.buscarPorPaquete('com.vigila.dos')?.esWatchware, isTrue);
      expect(base.buscarPorPaquete('com.espia.uno')?.esWatchware, isFalse);
    });
  });

  group('DetectorStalkerware', () {
    final detector = DetectorStalkerware(_base());

    test('una app de la lista es de riesgo alto', () {
      final hallazgos = detector.detectar([_app('com.espia.uno')]);

      expect(hallazgos, hasLength(1));
      expect(hallazgos.single.puntos, 10);
      expect(hallazgos.single.nivel, NivelRiesgo.alto);
      expect(hallazgos.single.motivos.first.descripcion, contains('stalkerware'));
    });

    test('una app de monitoreo es de riesgo medio', () {
      final hallazgos = detector.detectar([_app('com.vigila.dos')]);

      expect(hallazgos.single.puntos, 6);
      expect(hallazgos.single.nivel, NivelRiesgo.medio);
      expect(hallazgos.single.motivos.first.descripcion, contains('monitoreo'));
    });

    test('detecta la app por su certificado aunque el paquete sea otro', () {
      final hallazgos = detector.detectar([
        _app('com.cambiada.nombre', firmasSha256: const ['ABC123']),
      ]);

      expect(hallazgos, hasLength(1));
      expect(hallazgos.single.nivel, NivelRiesgo.alto);
    });

    test('ignora las apps normales', () {
      final hallazgos = detector.detectar([_app('com.normal.app')]);

      expect(hallazgos, isEmpty);
    });

    test('marca como sospechosa una app oculta con permisos riesgosos', () {
      final hallazgos = detector.detectar([
        _app('com.oculta.app', tieneIcono: false, usaAccesibilidad: true),
      ]);

      expect(hallazgos, hasLength(1));
      expect(hallazgos.single.puntos, 6);
      expect(hallazgos.single.nivel, NivelRiesgo.medio);
    });

    test('una app sin ícono pero sin otros riesgos no es sospechosa', () {
      final hallazgos = detector.detectar([
        _app('com.servicio.app', tieneIcono: false),
      ]);

      expect(hallazgos, isEmpty);
    });

    test('ordena los hallazgos del más al menos grave', () {
      final hallazgos = detector.detectar([
        _app('com.vigila.dos'),
        _app('com.espia.uno'),
      ]);

      expect(hallazgos.map((h) => h.aplicacion.paquete), [
        'com.espia.uno',
        'com.vigila.dos',
      ]);
    });
  });
}
