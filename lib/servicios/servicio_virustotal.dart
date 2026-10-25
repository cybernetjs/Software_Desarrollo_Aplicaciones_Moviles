import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../modelos/resultado_virustotal.dart';

class ErrorVirusTotal implements Exception {
  const ErrorVirusTotal(this.mensaje);

  final String mensaje;
}

class _Respuesta {
  const _Respuesta(this.codigo, this.cuerpo);

  final int codigo;
  final String cuerpo;
}

class ServicioVirusTotal {
  ServicioVirusTotal({String? direccionApi})
      : _direccionApi = direccionApi ?? direccionOficial;

  static const String direccionOficial = 'https://www.virustotal.com/api/v3';
  static const String _mensajeFormato = 'No se entendió la respuesta del servicio.';
  static const Duration _espera = Duration(seconds: 15);
  static const Duration _esperaLectura = Duration(seconds: 30);
  static const Duration _esperaSubida = Duration(minutes: 5);
  static const Duration _ventana = Duration(minutes: 1);
  static const int _consultasPorMinuto = 4;
  static const int _tamanoMaximoRespuesta = 5 * 1024 * 1024;
  static const int _limiteSubidaDirecta = 32 * 1024 * 1024;
  static const int _codigoArchivoGrande = 413;
  static const int _codigoDemasiadasPeticiones = 429;

  static final RegExp _formatoHuella = RegExp(r'^[a-fA-F0-9]{64}$');

  final String _direccionApi;
  final List<DateTime> _consultasRecientes = [];

  Future<ResultadoVirusTotal?> consultarArchivo({
    required String sha256,
    required String clave,
  }) async {
    if (!_formatoHuella.hasMatch(sha256)) {
      throw const ErrorVirusTotal('La huella del archivo no es válida.');
    }

    final respuesta = await _pedir('$_direccionApi/files/${sha256.toLowerCase()}', clave);
    if (respuesta.codigo == HttpStatus.notFound) return null;
    if (respuesta.codigo != HttpStatus.ok) throw _errorPorCodigo(respuesta.codigo);

    final atributos = _atributosDe(respuesta.cuerpo);
    return _construirResultado(
      sha256,
      atributos['last_analysis_stats'],
      atributos['last_analysis_results'],
    );
  }

  Future<String> subirArchivo({
    required File archivo,
    required String clave,
  }) async {
    final tamano = await archivo.length();
    final destino = tamano > _limiteSubidaDirecta
        ? await _pedirDireccionDeSubida(clave)
        : '$_direccionApi/files';

    final respuesta = await _subir(destino, archivo, tamano, clave);
    if (respuesta.codigo != HttpStatus.ok) throw _errorPorCodigo(respuesta.codigo);

    final identificador = _datosDe(respuesta.cuerpo)['id'];
    if (identificador is! String || identificador.isEmpty) {
      throw const ErrorVirusTotal(_mensajeFormato);
    }
    return identificador;
  }

  Future<ResultadoVirusTotal?> consultarAnalisis({
    required String identificador,
    required String sha256,
    required String clave,
  }) async {
    final direccion = '$_direccionApi/analyses/${Uri.encodeComponent(identificador)}';
    final respuesta = await _pedir(direccion, clave);
    if (respuesta.codigo != HttpStatus.ok) throw _errorPorCodigo(respuesta.codigo);

    final atributos = _atributosDe(respuesta.cuerpo);
    if (atributos['status'] != 'completed') return null;

    return _construirResultado(sha256, atributos['stats'], atributos['results']);
  }

  Future<String> _pedirDireccionDeSubida(String clave) async {
    final respuesta = await _pedir('$_direccionApi/files/upload_url', clave);
    if (respuesta.codigo != HttpStatus.ok) throw _errorPorCodigo(respuesta.codigo);

    final raiz = _decodificar(respuesta.cuerpo);
    final direccion = raiz is Map ? raiz['data'] : null;
    final uri = direccion is String ? Uri.tryParse(direccion) : null;
    if (uri == null || uri.scheme != 'https' || !uri.host.endsWith('virustotal.com')) {
      throw const ErrorVirusTotal('El servicio no dio una dirección de subida válida.');
    }
    return uri.toString();
  }

  Future<_Respuesta> _pedir(String direccion, String clave) {
    return _protegido(() async {
      await _esperarTurno();

      final cliente = HttpClient()..connectionTimeout = _espera;
      try {
        final peticion = await cliente.getUrl(Uri.parse(direccion)).timeout(_espera);
        _prepararCabeceras(peticion, clave);

        final respuesta = await peticion.close().timeout(_espera);
        final cuerpo = await _leer(respuesta).timeout(_esperaLectura);
        return _Respuesta(respuesta.statusCode, cuerpo);
      } finally {
        cliente.close(force: true);
      }
    });
  }

  Future<_Respuesta> _subir(
    String direccion,
    File archivo,
    int tamano,
    String clave,
  ) {
    return _protegido(() async {
      await _esperarTurno();

      final cliente = HttpClient()..connectionTimeout = _espera;
      try {
        final frontera = 'frontera-${DateTime.now().microsecondsSinceEpoch}';
        final cabecera = utf8.encode(
          '--$frontera\r\n'
          'Content-Disposition: form-data; name="file"; filename="archivo.apk"\r\n'
          'Content-Type: application/octet-stream\r\n\r\n',
        );
        final pie = utf8.encode('\r\n--$frontera--\r\n');

        final peticion = await cliente.postUrl(Uri.parse(direccion)).timeout(_espera);
        _prepararCabeceras(peticion, clave);
        peticion.headers.contentType = ContentType(
          'multipart',
          'form-data',
          parameters: {'boundary': frontera},
        );
        peticion.contentLength = cabecera.length + tamano + pie.length;

        peticion.add(cabecera);
        await peticion.addStream(archivo.openRead()).timeout(_esperaSubida);
        peticion.add(pie);

        final respuesta = await peticion.close().timeout(_esperaSubida);
        final cuerpo = await _leer(respuesta).timeout(_esperaLectura);
        return _Respuesta(respuesta.statusCode, cuerpo);
      } finally {
        cliente.close(force: true);
      }
    });
  }

  Future<T> _protegido<T>(Future<T> Function() accion) async {
    try {
      return await accion();
    } on SocketException {
      throw const ErrorVirusTotal('No hay conexión a internet.');
    } on TimeoutException {
      throw const ErrorVirusTotal('Tardó demasiado en responder.');
    } on HandshakeException {
      throw const ErrorVirusTotal('No se pudo hacer la conexión segura.');
    } on HttpException {
      throw const ErrorVirusTotal('No se pudo completar la consulta.');
    }
  }

  Future<void> _esperarTurno() async {
    while (true) {
      final ahora = DateTime.now();
      _consultasRecientes.removeWhere(
        (momento) => ahora.difference(momento) >= _ventana,
      );

      if (_consultasRecientes.length < _consultasPorMinuto) {
        _consultasRecientes.add(ahora);
        return;
      }

      final pendiente = _ventana - ahora.difference(_consultasRecientes.first);
      await Future<void>.delayed(pendiente + const Duration(milliseconds: 200));
    }
  }

  void _prepararCabeceras(HttpClientRequest peticion, String clave) {
    peticion.headers.set('x-apikey', clave);
    peticion.headers.set(HttpHeaders.acceptHeader, 'application/json');
  }

  Future<String> _leer(HttpClientResponse respuesta) async {
    final bytes = BytesBuilder(copy: false);

    await for (final bloque in respuesta) {
      bytes.add(bloque);
      if (bytes.length > _tamanoMaximoRespuesta) {
        throw const ErrorVirusTotal('La respuesta es demasiado grande.');
      }
    }
    return utf8.decode(bytes.takeBytes(), allowMalformed: true);
  }

  ErrorVirusTotal _errorPorCodigo(int codigo) {
    switch (codigo) {
      case HttpStatus.unauthorized:
        return const ErrorVirusTotal('La clave del servicio no es válida.');
      case HttpStatus.forbidden:
        return const ErrorVirusTotal('La clave no tiene permiso para esto.');
      case _codigoArchivoGrande:
        return const ErrorVirusTotal('El archivo es demasiado grande.');
      case _codigoDemasiadasPeticiones:
        return const ErrorVirusTotal(
          'Se acabó el límite gratuito (4 por minuto y 500 por día). Prueba más tarde.',
        );
      default:
        return ErrorVirusTotal('El servicio respondió con el código $codigo.');
    }
  }

  ResultadoVirusTotal _construirResultado(
    String sha256,
    Object? estadisticas,
    Object? resultados,
  ) {
    if (estadisticas is! Map) throw const ErrorVirusTotal(_mensajeFormato);

    return ResultadoVirusTotal(
      sha256: sha256,
      maliciosos: _entero(estadisticas['malicious']),
      sospechosos: _entero(estadisticas['suspicious']),
      inofensivos: _entero(estadisticas['harmless']),
      sinDetectar: _entero(estadisticas['undetected']),
      detecciones: _leerDetecciones(resultados),
    );
  }

  List<DeteccionAntivirus> _leerDetecciones(Object? resultados) {
    if (resultados is! Map) return const [];

    final detecciones = <DeteccionAntivirus>[];
    for (final entrada in resultados.values) {
      if (entrada is! Map) continue;

      final categoria = entrada['category'];
      if (categoria != 'malicious' && categoria != 'suspicious') continue;

      final antivirus = entrada['engine_name'];
      final amenaza = entrada['result'];
      detecciones.add(
        DeteccionAntivirus(
          antivirus: antivirus is String ? antivirus : 'Un antivirus',
          amenaza: amenaza is String ? amenaza : '',
          sospechosa: categoria == 'suspicious',
        ),
      );
    }

    detecciones.sort((a, b) {
      if (a.sospechosa != b.sospechosa) return a.sospechosa ? 1 : -1;
      return a.antivirus.compareTo(b.antivirus);
    });
    return detecciones;
  }

  Map<dynamic, dynamic> _atributosDe(String cuerpo) {
    final atributos = _datosDe(cuerpo)['attributes'];
    if (atributos is! Map) throw const ErrorVirusTotal(_mensajeFormato);
    return atributos;
  }

  Map<dynamic, dynamic> _datosDe(String cuerpo) {
    final raiz = _decodificar(cuerpo);
    final datos = raiz is Map ? raiz['data'] : null;
    if (datos is! Map) throw const ErrorVirusTotal(_mensajeFormato);
    return datos;
  }

  Object? _decodificar(String cuerpo) {
    try {
      return jsonDecode(cuerpo);
    } on FormatException {
      throw const ErrorVirusTotal(_mensajeFormato);
    }
  }

  int _entero(Object? valor) => valor is num ? valor.toInt() : 0;
}