import 'dart:io';

import 'package:flutter/foundation.dart';

import '../modelos/resultado_virustotal.dart';
import '../servicios/configuracion_virustotal.dart';
import '../servicios/servicio_virustotal.dart';

enum EtapaEnLinea { revisando, subiendo, analizando }

class ControladorVirusTotal extends ChangeNotifier {
  ControladorVirusTotal({
    ServicioVirusTotal? servicio,
    String? clave,
    bool subirSiempre = false,
  })  : _servicio = servicio ?? ServicioVirusTotal(),
        _clave = clave ?? ConfiguracionVirusTotal.clave,
        _subirSiempre = subirSiempre;

  static final ControladorVirusTotal compartido = ControladorVirusTotal();

  static const Duration _primeraPausa = Duration(seconds: 8);
  static const Duration _pausaEntreRevisiones = Duration(seconds: 15);
  static const int _maximoRevisiones = 20;
  static const int _tamanoMaximo = 100 * 1024 * 1024;

  final ServicioVirusTotal _servicio;
  final String _clave;
  final bool _subirSiempre;
  final Map<String, ResultadoVirusTotal> _resultados = {};
  final Map<String, String> _errores = {};
  final Map<String, EtapaEnLinea> _etapas = {};

  bool get disponible => _clave.isNotEmpty;

  ResultadoVirusTotal? resultadoDe(String sha256) => _resultados[sha256];
  String? errorDe(String sha256) => _errores[sha256];
  EtapaEnLinea? etapaDe(String sha256) => _etapas[sha256];

  Future<void> analizar({
    required String sha256,
    required String ruta,
    bool borrarAlTerminar = false,
    bool repetir = false,
  }) async {
    if (!disponible || _etapas.containsKey(sha256)) return;
    if (!repetir && _resultados.containsKey(sha256)) return;

    _errores.remove(sha256);
    _cambiarEtapa(
      sha256,
      _subirSiempre ? EtapaEnLinea.subiendo : EtapaEnLinea.revisando,
    );

    try {
      _resultados[sha256] = await _obtenerResultado(sha256, ruta);
      if (borrarAlTerminar) await _borrar(ruta);
    } on ErrorVirusTotal catch (error) {
      _errores[sha256] = error.mensaje;
    } on FileSystemException {
      _errores[sha256] = 'No se pudo leer el archivo.';
    } finally {
      _etapas.remove(sha256);
      notifyListeners();
    }
  }

  Future<ResultadoVirusTotal> _obtenerResultado(String sha256, String ruta) async {
    if (!_subirSiempre) {
      final conocido = await _servicio.consultarArchivo(sha256: sha256, clave: _clave);
      if (conocido != null) return conocido;
    }
    return _subirYEsperar(sha256, ruta);
  }

  Future<ResultadoVirusTotal> _subirYEsperar(String sha256, String ruta) async {
    final archivo = File(ruta);
    if (!await archivo.exists()) {
      throw const ErrorVirusTotal(
        'El archivo ya no está en el teléfono. Vuelve a elegirlo.',
      );
    }
    if (await archivo.length() > _tamanoMaximo) {
      throw ErrorVirusTotal(
        'El archivo pesa más de ${_tamanoMaximo ~/ (1024 * 1024)} MB y no se puede subir.',
      );
    }

    _cambiarEtapa(sha256, EtapaEnLinea.subiendo);
    final identificador = await _servicio.subirArchivo(
      archivo: archivo,
      clave: _clave,
    );

    _cambiarEtapa(sha256, EtapaEnLinea.analizando);
    for (var revision = 0; revision < _maximoRevisiones; revision++) {
      await Future<void>.delayed(
        revision == 0 ? _primeraPausa : _pausaEntreRevisiones,
      );

      final resultado = await _servicio.consultarAnalisis(
        identificador: identificador,
        sha256: sha256,
        clave: _clave,
      );
      if (resultado != null) return resultado;
    }

    throw const ErrorVirusTotal('Sigue analizando. Prueba otra vez en unos minutos.');
  }

  void _cambiarEtapa(String sha256, EtapaEnLinea etapa) {
    _etapas[sha256] = etapa;
    notifyListeners();
  }

  Future<void> _borrar(String ruta) async {
    try {
      await File(ruta).delete();
    } on FileSystemException {
      return;
    }
  }
}