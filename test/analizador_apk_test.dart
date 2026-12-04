import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_tarea/modelos/informacion_apk.dart';
import 'package:sistema_tarea/modelos/nivel_riesgo.dart';
import 'package:sistema_tarea/servicios/analizador_apk.dart';
import 'package:sistema_tarea/servicios/base_firmas.dart';

final String _huella = 'ab' * 32;

InformacionApk _apk({
  String nombreArchivo = 'app.apk',
  String? sha256,
  bool esApk = true,
  List<String> permisos = const [],
  bool usaAccesibilidad = false,
  bool esAdministrador = false,
  String? firma = 'AA:BB',
  bool instalada = false,
  String? firmaInstalada,
}) {
  return InformacionApk(
    nombreArchivo: nombreArchivo,
    tamano: 1024,
    sha256: sha256 ?? _huella,
    esApk: esApk,
    paquete: 'com.prueba.app',
    nombreApp: 'Prueba',
    version: '1.0',
    permisos: permisos,
    usaAccesibilidad: usaAccesibilidad,
    esAdministrador: esAdministrador,
    firma: firma,
    instalada: instalada,
    firmaInstalada: firmaInstalada,
  );
}

void main() {
  group('AnalizadorApk', () {
    test('un APK firmado y sin permisos delicados es de riesgo bajo', () {
      final resultado = AnalizadorApk().analizar(_apk());

      expect(resultado.puntos, 0);
      expect(resultado.nivel, NivelRiesgo.bajo);
    });

    test('un APK sin firma suma 5 puntos y es de riesgo medio', () {
      final resultado = AnalizadorApk().analizar(_apk(firma: null));

      expect(resultado.puntos, 5);
      expect(resultado.nivel, NivelRiesgo.medio);
    });

    test('un hash conocido se marca como riesgo alto', () {
      final analizador = AnalizadorApk(baseFirmas: BaseFirmas({_huella}));

      final resultado = analizador.analizar(_apk());

      expect(resultado.puntos, 10);
      expect(resultado.nivel, NivelRiesgo.alto);
    });

    test('el hash conocido se reconoce aunque venga en mayúsculas', () {
      final analizador = AnalizadorApk(baseFirmas: BaseFirmas({_huella}));

      final resultado = analizador.analizar(
        _apk(sha256: _huella.toUpperCase()),
      );

      expect(resultado.nivel, NivelRiesgo.alto);
    });

    test('una firma distinta a la de la app instalada suma 8 puntos', () {
      final resultado = AnalizadorApk().analizar(
        _apk(instalada: true, firmaInstalada: 'CC:DD'),
      );

      expect(resultado.puntos, 8);
      expect(resultado.nivel, NivelRiesgo.alto);
    });

    test('la misma firma que la instalada no suma puntos', () {
      final resultado = AnalizadorApk().analizar(
        _apk(instalada: true, firmaInstalada: 'AA:BB'),
      );

      expect(resultado.puntos, 0);
    });

    test('se combinan los permisos y las características del archivo', () {
      final resultado = AnalizadorApk().analizar(
        _apk(
          usaAccesibilidad: true,
          permisos: const ['android.permission.READ_SMS'],
        ),
      );

      expect(resultado.puntos, 5);
      expect(resultado.nivel, NivelRiesgo.medio);
    });

    test('un paquete .xapk queda en riesgo medio sin análisis profundo', () {
      final resultado = AnalizadorApk().analizar(
        _apk(nombreArchivo: 'juego.XAPK', esApk: false),
      );

      expect(resultado.puntos, 5);
      expect(resultado.nivel, NivelRiesgo.medio);
      expect(resultado.motivos, hasLength(1));
    });

    test('un archivo que no es APK es de riesgo alto', () {
      final resultado = AnalizadorApk().analizar(
        _apk(nombreArchivo: 'documento.txt', esApk: false),
      );

      expect(resultado.puntos, 10);
      expect(resultado.nivel, NivelRiesgo.alto);
    });
  });

  group('InformacionApk.tamanoLegible', () {
    InformacionApk conTamano(int tamano) => InformacionApk(
          nombreArchivo: 'a.apk',
          tamano: tamano,
          sha256: _huella,
          esApk: true,
          paquete: null,
          nombreApp: null,
          version: null,
          permisos: const [],
          usaAccesibilidad: false,
          esAdministrador: false,
          firma: null,
          instalada: false,
          firmaInstalada: null,
        );

    test('formatea bytes, KB y MB', () {
      expect(conTamano(500).tamanoLegible, '500 B');
      expect(conTamano(1536).tamanoLegible, '1.5 KB');
      expect(conTamano(1048576).tamanoLegible, '1.0 MB');
    });

    test('usa el nombre del archivo si no hay nombre de app', () {
      expect(conTamano(1).nombreMostrado, 'a.apk');
    });
  });
}
