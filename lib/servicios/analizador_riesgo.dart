import 'package:flutter/material.dart';

import '../modelos/aplicacion_instalada.dart';
import '../modelos/motivo_riesgo.dart';
import '../modelos/nivel_riesgo.dart';
import '../modelos/resultado_analisis.dart';

typedef _ReglaPermiso = ({
  Set<String> permisos,
  int puntos,
  IconData icono,
  String motivo,
});

typedef EvaluacionRiesgo = ({int puntos, List<MotivoRiesgo> motivos});

class AnalizadorRiesgo {
  static const int _umbralMedio = 5;
  static const int _umbralAlto = 8;

  static const Set<String> _tiendasConfiables = {
    'com.android.vending',
    'com.sec.android.app.samsungapps',
    'com.huawei.appmarket',
    'com.amazon.venezia',
  };

  static const List<_ReglaPermiso> _reglasPermisos = [
    (
      permisos: {
        'android.permission.READ_SMS',
        'android.permission.RECEIVE_SMS',
        'android.permission.SEND_SMS',
      },
      puntos: 2,
      icono: Icons.sms,
      motivo: 'Lee o envía SMS',
    ),
    (
      permisos: {'android.permission.RECORD_AUDIO'},
      puntos: 1,
      icono: Icons.mic,
      motivo: 'Puede usar el micrófono',
    ),
    (
      permisos: {'android.permission.ACCESS_BACKGROUND_LOCATION'},
      puntos: 2,
      icono: Icons.location_on,
      motivo: 'Ve tu ubicación en segundo plano',
    ),
    (
      permisos: {'android.permission.READ_CALL_LOG'},
      puntos: 1,
      icono: Icons.call,
      motivo: 'Lee tu registro de llamadas',
    ),
    (
      permisos: {'android.permission.SYSTEM_ALERT_WINDOW'},
      puntos: 2,
      icono: Icons.layers,
      motivo: 'Puede mostrarse encima de otras apps',
    ),
    (
      permisos: {'android.permission.REQUEST_INSTALL_PACKAGES'},
      puntos: 1,
      icono: Icons.install_mobile,
      motivo: 'Puede pedir instalar otras apps',
    ),
  ];

  ResultadoAnalisis analizar(AplicacionInstalada aplicacion) {
    final evaluacion = evaluarCaracteristicas(
      permisos: aplicacion.permisos,
      usaAccesibilidad: aplicacion.usaAccesibilidad,
      esAdministrador: aplicacion.esAdministrador,
      tieneIcono: aplicacion.tieneIcono,
    );

    var puntos = evaluacion.puntos;
    final motivos = [...evaluacion.motivos];

    if (!_tiendasConfiables.contains(aplicacion.origen)) {
      puntos += 1;
      motivos.add(
        const MotivoRiesgo(
          Icons.storefront,
          'No viene de una tienda confiable',
        ),
      );
    }

    return ResultadoAnalisis(
      aplicacion: aplicacion,
      puntos: puntos,
      nivel: calcularNivel(puntos),
      motivos: motivos,
    );
  }

  EvaluacionRiesgo evaluarCaracteristicas({
    required List<String> permisos,
    required bool usaAccesibilidad,
    required bool esAdministrador,
    required bool tieneIcono,
  }) {
    var puntos = 0;
    final motivos = <MotivoRiesgo>[];

    void sumar(int valor, IconData icono, String descripcion) {
      puntos += valor;
      motivos.add(MotivoRiesgo(icono, descripcion));
    }

    if (usaAccesibilidad) {
      sumar(
        3,
        Icons.accessibility_new,
        'Usa accesibilidad: puede leer la pantalla',
      );
    }
    if (esAdministrador) {
      sumar(
        3,
        Icons.admin_panel_settings,
        'Es administrador del dispositivo',
      );
    }
    if (!tieneIcono) {
      sumar(
        3,
        Icons.visibility_off,
        'No tiene ícono en el menú',
      );
    }
    for (final regla in _reglasPermisos) {
      if (permisos.any(regla.permisos.contains)) {
        sumar(regla.puntos, regla.icono, regla.motivo);
      }
    }

    return (puntos: puntos, motivos: motivos);
  }

  NivelRiesgo calcularNivel(int puntos) {
    if (puntos >= _umbralAlto) return NivelRiesgo.alto;
    if (puntos >= _umbralMedio) return NivelRiesgo.medio;
    return NivelRiesgo.bajo;
  }
}