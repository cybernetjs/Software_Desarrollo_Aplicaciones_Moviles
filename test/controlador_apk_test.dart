import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_tarea/controladores/controlador_analisis.dart';
import 'package:sistema_tarea/controladores/controlador_apk.dart';
import 'package:sistema_tarea/modelos/informacion_apk.dart';
import 'package:sistema_tarea/servicios/servicio_apk.dart';

class _ServicioFalso extends ServicioApk {
  _ServicioFalso(this._accion);

  final Future<InformacionApk?> Function() _accion;

  @override
  Future<InformacionApk?> elegirApk() => _accion();
}

InformacionApk _informacion() {
  return InformacionApk(
    nombreArchivo: 'app.apk',
    tamano: 2048,
    sha256: 'ab' * 32,
    esApk: true,
    paquete: 'com.prueba.app',
    nombreApp: 'Prueba',
    version: '1.0',
    permisos: const [],
    usaAccesibilidad: false,
    esAdministrador: false,
    firma: 'AA:BB',
    instalada: false,
    firmaInstalada: null,
  );
}

void main() {
  test('empieza inactivo y sin resultado', () {
    final controlador = ControladorApk(
      servicio: _ServicioFalso(() async => null),
    );

    expect(controlador.estado, EstadoAnalisis.inactivo);
    expect(controlador.resultado, isNull);
  });

  test('analiza el archivo elegido', () async {
    final controlador = ControladorApk(
      servicio: _ServicioFalso(() async => _informacion()),
    );

    await controlador.elegirArchivo();

    expect(controlador.estado, EstadoAnalisis.completado);
    expect(controlador.resultado?.informacion.nombreArchivo, 'app.apk');
    expect(controlador.mensajeError, isNull);
  });

  test('si se cancela la selección vuelve a inactivo', () async {
    final controlador = ControladorApk(
      servicio: _ServicioFalso(() async => null),
    );

    await controlador.elegirArchivo();

    expect(controlador.estado, EstadoAnalisis.inactivo);
    expect(controlador.resultado, isNull);
  });

  test('si se cancela después de un análisis conserva el resultado', () async {
    var llamadas = 0;
    final controlador = ControladorApk(
      servicio: _ServicioFalso(() async {
        llamadas++;
        return llamadas == 1 ? _informacion() : null;
      }),
    );

    await controlador.elegirArchivo();
    await controlador.elegirArchivo();

    expect(controlador.estado, EstadoAnalisis.completado);
    expect(controlador.resultado, isNotNull);
  });

  test('muestra el mensaje de un error de la plataforma', () async {
    final controlador = ControladorApk(
      servicio: _ServicioFalso(
        () async => throw PlatformException(
          code: 'ERROR_APK',
          message: 'No se pudo abrir el archivo.',
        ),
      ),
    );

    await controlador.elegirArchivo();

    expect(controlador.estado, EstadoAnalisis.error);
    expect(controlador.mensajeError, 'No se pudo abrir el archivo.');
  });

  test('avisa cuando la plataforma no es Android', () async {
    final controlador = ControladorApk(
      servicio: _ServicioFalso(() async => throw MissingPluginException()),
    );

    await controlador.elegirArchivo();

    expect(controlador.estado, EstadoAnalisis.error);
    expect(
      controlador.mensajeError,
      'El escáner de archivos solo está disponible en Android.',
    );
  });

  test('notifica a quienes escuchan al cambiar de estado', () async {
    final controlador = ControladorApk(
      servicio: _ServicioFalso(() async => _informacion()),
    );
    var avisos = 0;
    controlador.addListener(() => avisos++);

    await controlador.elegirArchivo();

    expect(avisos, greaterThanOrEqualTo(2));
  });
}
