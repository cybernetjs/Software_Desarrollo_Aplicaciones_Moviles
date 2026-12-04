import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_tarea/modelos/aplicacion_instalada.dart';
import 'package:sistema_tarea/modelos/nivel_riesgo.dart';
import 'package:sistema_tarea/servicios/analizador_riesgo.dart';

AplicacionInstalada _app({
  String? origen = 'com.android.vending',
  List<String> permisos = const [],
  bool tieneIcono = true,
  bool usaAccesibilidad = false,
  bool esAdministrador = false,
}) {
  return AplicacionInstalada(
    nombre: 'Prueba',
    paquete: 'com.prueba.app',
    esSistema: false,
    origen: origen,
    permisos: permisos,
    tieneIcono: tieneIcono,
    usaAccesibilidad: usaAccesibilidad,
    esAdministrador: esAdministrador,
    firmasSha1: const [],
    firmasSha256: const [],
  );
}

void main() {
  final analizador = AnalizadorRiesgo();

  group('AnalizadorRiesgo.analizar', () {
    test('una app limpia de una tienda confiable tiene riesgo bajo', () {
      final resultado = analizador.analizar(_app());

      expect(resultado.puntos, 0);
      expect(resultado.nivel, NivelRiesgo.bajo);
      expect(resultado.motivos, isEmpty);
    });

    test('una app sin origen conocido suma un punto', () {
      final resultado = analizador.analizar(_app(origen: null));

      expect(resultado.puntos, 1);
      expect(resultado.nivel, NivelRiesgo.bajo);
      expect(resultado.motivos, hasLength(1));
    });

    test('accesibilidad y administrador llevan a riesgo medio', () {
      final resultado = analizador.analizar(
        _app(usaAccesibilidad: true, esAdministrador: true),
      );

      expect(resultado.puntos, 6);
      expect(resultado.nivel, NivelRiesgo.medio);
    });

    test('SMS, accesibilidad y administrador llevan a riesgo alto', () {
      final resultado = analizador.analizar(
        _app(
          usaAccesibilidad: true,
          esAdministrador: true,
          permisos: const ['android.permission.READ_SMS'],
        ),
      );

      expect(resultado.puntos, 8);
      expect(resultado.nivel, NivelRiesgo.alto);
    });

    test('sin ícono y fuera de tienda suma 4 puntos', () {
      final resultado = analizador.analizar(
        _app(origen: 'com.desconocido', tieneIcono: false),
      );

      expect(resultado.puntos, 4);
      expect(resultado.nivel, NivelRiesgo.bajo);
    });

    test('los permisos del mismo grupo se cuentan una sola vez', () {
      final resultado = analizador.analizar(
        _app(
          permisos: const [
            'android.permission.READ_SMS',
            'android.permission.SEND_SMS',
            'android.permission.RECEIVE_SMS',
          ],
        ),
      );

      expect(resultado.puntos, 2);
      expect(resultado.motivos, hasLength(1));
    });

    test('todos los permisos delicados suman 9 puntos', () {
      final resultado = analizador.analizar(
        _app(
          permisos: const [
            'android.permission.READ_SMS',
            'android.permission.RECORD_AUDIO',
            'android.permission.ACCESS_BACKGROUND_LOCATION',
            'android.permission.READ_CALL_LOG',
            'android.permission.SYSTEM_ALERT_WINDOW',
            'android.permission.REQUEST_INSTALL_PACKAGES',
          ],
        ),
      );

      expect(resultado.puntos, 9);
      expect(resultado.nivel, NivelRiesgo.alto);
    });

    test('un permiso que no está en las reglas no suma puntos', () {
      final resultado = analizador.analizar(
        _app(permisos: const ['android.permission.INTERNET']),
      );

      expect(resultado.puntos, 0);
    });
  });

  group('AnalizadorRiesgo.calcularNivel', () {
    test('respeta los umbrales de 5 y 8 puntos', () {
      expect(analizador.calcularNivel(0), NivelRiesgo.bajo);
      expect(analizador.calcularNivel(4), NivelRiesgo.bajo);
      expect(analizador.calcularNivel(5), NivelRiesgo.medio);
      expect(analizador.calcularNivel(7), NivelRiesgo.medio);
      expect(analizador.calcularNivel(8), NivelRiesgo.alto);
      expect(analizador.calcularNivel(20), NivelRiesgo.alto);
    });
  });
}
