import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_tarea/modelos/estado_wifi.dart';
import 'package:sistema_tarea/modelos/nivel_riesgo.dart';
import 'package:sistema_tarea/modelos/red_wifi.dart';
import 'package:sistema_tarea/modelos/tipo_seguridad.dart';
import 'package:sistema_tarea/modelos/verificacion_seguridad.dart';
import 'package:sistema_tarea/servicios/auditor_wifi.dart';

RedWifi _red(String nombre, TipoSeguridad seguridad, {String bssid = 'aa:bb'}) {
  return RedWifi(
    nombre: nombre,
    bssid: bssid,
    senal: -50,
    frecuencia: 2412,
    seguridad: seguridad,
  );
}

EstadoWifi _estado({
  ConexionWifi? conexion,
  List<RedWifi> redes = const [],
}) {
  return EstadoWifi(
    wifiActivo: true,
    ubicacionActiva: true,
    conexion: conexion,
    redes: redes,
  );
}

ConexionWifi _conexion(String nombre, TipoSeguridad? seguridad) {
  return ConexionWifi(
    nombre: nombre,
    senal: -40,
    velocidadEnlace: 100,
    frecuencia: 5000,
    seguridad: seguridad,
  );
}

VerificacionSeguridad _buscar(List<VerificacionSeguridad> lista, String titulo) {
  return lista.firstWhere((verificacion) => verificacion.titulo == titulo);
}

void main() {
  final auditor = AuditorWifi();

  test('sin conexión no incluye la verificación de red conectada', () {
    final verificaciones = auditor.auditar(_estado());

    expect(verificaciones, hasLength(3));
    expect(
      verificaciones.any((v) => v.titulo == 'Red conectada'),
      isFalse,
    );
  });

  group('red conectada', () {
    test('WPA2 es de riesgo bajo', () {
      final verificacion = _buscar(
        auditor.auditar(_estado(conexion: _conexion('Casa', TipoSeguridad.wpa2))),
        'Red conectada',
      );

      expect(verificacion.nivel, NivelRiesgo.bajo);
      expect(verificacion.detalle, 'Casa usa WPA2');
    });

    test('una red abierta es de riesgo alto', () {
      final verificacion = _buscar(
        auditor.auditar(
          _estado(conexion: _conexion('Casa', TipoSeguridad.abierta)),
        ),
        'Red conectada',
      );

      expect(verificacion.nivel, NivelRiesgo.alto);
      expect(verificacion.detalle, 'Casa no tiene contraseña');
    });

    test('WEP es de riesgo alto', () {
      final verificacion = _buscar(
        auditor.auditar(_estado(conexion: _conexion('Casa', TipoSeguridad.wep))),
        'Red conectada',
      );

      expect(verificacion.nivel, NivelRiesgo.alto);
    });

    test('si no se conoce el cifrado es de riesgo medio', () {
      final verificacion = _buscar(
        auditor.auditar(_estado(conexion: _conexion('Casa', null))),
        'Red conectada',
      );

      expect(verificacion.nivel, NivelRiesgo.medio);
    });
  });

  group('redes cercanas', () {
    test('cuenta las redes abiertas', () {
      final redes = [
        _red('Uno', TipoSeguridad.abierta),
        _red('Dos', TipoSeguridad.abierta),
        _red('Tres', TipoSeguridad.wpa2),
      ];

      final verificacion = _buscar(
        auditor.auditar(_estado(redes: redes)),
        'Redes abiertas',
      );

      expect(verificacion.nivel, NivelRiesgo.medio);
      expect(verificacion.detalle, 'Hay 2 redes sin contraseña cerca');
    });

    test('usa el singular cuando hay una sola red abierta', () {
      final verificacion = _buscar(
        auditor.auditar(_estado(redes: [_red('Uno', TipoSeguridad.abierta)])),
        'Redes abiertas',
      );

      expect(verificacion.detalle, 'Hay 1 red sin contraseña cerca');
    });

    test('sin redes abiertas es de riesgo bajo', () {
      final verificacion = _buscar(
        auditor.auditar(_estado(redes: [_red('Uno', TipoSeguridad.wpa3)])),
        'Redes abiertas',
      );

      expect(verificacion.nivel, NivelRiesgo.bajo);
    });

    test('cuenta las redes con WEP o WPA', () {
      final redes = [
        _red('Uno', TipoSeguridad.wep),
        _red('Dos', TipoSeguridad.wpa),
        _red('Tres', TipoSeguridad.wpa2),
      ];

      final verificacion = _buscar(
        auditor.auditar(_estado(redes: redes)),
        'Cifrado obsoleto',
      );

      expect(verificacion.nivel, NivelRiesgo.medio);
      expect(verificacion.detalle, 'Hay 2 redes con WEP o WPA');
    });

    test('detecta el mismo nombre con y sin contraseña', () {
      final redes = [
        _red('Cafe', TipoSeguridad.abierta, bssid: '11:11'),
        _red('Cafe', TipoSeguridad.wpa2, bssid: '22:22'),
      ];

      final verificacion = _buscar(
        auditor.auditar(_estado(redes: redes)),
        'Posibles redes falsas',
      );

      expect(verificacion.nivel, NivelRiesgo.medio);
      expect(verificacion.detalle, contains('Cafe'));
    });

    test('el mismo nombre con la misma seguridad no es sospechoso', () {
      final redes = [
        _red('Oficina', TipoSeguridad.wpa2, bssid: '11:11'),
        _red('Oficina', TipoSeguridad.wpa2, bssid: '22:22'),
      ];

      final verificacion = _buscar(
        auditor.auditar(_estado(redes: redes)),
        'Posibles redes falsas',
      );

      expect(verificacion.nivel, NivelRiesgo.bajo);
    });

    test('las redes ocultas no se consideran duplicadas', () {
      final redes = [
        _red('', TipoSeguridad.abierta, bssid: '11:11'),
        _red('', TipoSeguridad.wpa2, bssid: '22:22'),
      ];

      final verificacion = _buscar(
        auditor.auditar(_estado(redes: redes)),
        'Posibles redes falsas',
      );

      expect(verificacion.nivel, NivelRiesgo.bajo);
    });
  });

  group('TipoSeguridad.desdeCapacidades', () {
    test('reconoce cada tipo de cifrado', () {
      expect(
        TipoSeguridad.desdeCapacidades('[WPA2-PSK-CCMP][ESS]'),
        TipoSeguridad.wpa2,
      );
      expect(
        TipoSeguridad.desdeCapacidades('[RSN-SAE-CCMP][ESS]'),
        TipoSeguridad.wpa3,
      );
      expect(
        TipoSeguridad.desdeCapacidades('[RSN-PSK-CCMP][RSN-SAE-CCMP][ESS]'),
        TipoSeguridad.wpa2Wpa3,
      );
      expect(
        TipoSeguridad.desdeCapacidades('[WPA-PSK-TKIP][ESS]'),
        TipoSeguridad.wpa,
      );
      expect(TipoSeguridad.desdeCapacidades('[WEP][ESS]'), TipoSeguridad.wep);
      expect(TipoSeguridad.desdeCapacidades('[OWE][ESS]'), TipoSeguridad.owe);
      expect(TipoSeguridad.desdeCapacidades('[ESS]'), TipoSeguridad.abierta);
    });

    test('solo WEP y WPA tienen cifrado débil', () {
      expect(TipoSeguridad.wep.tieneCifradoDebil, isTrue);
      expect(TipoSeguridad.wpa.tieneCifradoDebil, isTrue);
      expect(TipoSeguridad.wpa2.tieneCifradoDebil, isFalse);
      expect(TipoSeguridad.abierta.tieneCifradoDebil, isFalse);
    });
  });
}
