import 'package:flutter/material.dart';

import '../controladores/controlador_virustotal.dart';
import '../modelos/nivel_riesgo.dart';
import '../modelos/resultado_virustotal.dart';
import '../servicios/explicador_amenazas.dart';
import '../tema/colores.dart';
import '../tema/tema_aplicacion.dart';

class TarjetaVirusTotal extends StatefulWidget {
  const TarjetaVirusTotal({
    super.key,
    required this.sha256,
    required this.ruta,
    this.borrarAlTerminar = false,
    this.compacta = false,
    this.controlador,
  });

  final String sha256;
  final String? ruta;
  final bool borrarAlTerminar;
  final bool compacta;
  final ControladorVirusTotal? controlador;

  @override
  State<TarjetaVirusTotal> createState() => _EstadoTarjetaVirusTotal();
}

class _EstadoTarjetaVirusTotal extends State<TarjetaVirusTotal> {
  ControladorVirusTotal get _controlador =>
      widget.controlador ?? ControladorVirusTotal.compartido;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _analizar();
    });
  }

  void _analizar({bool repetir = false}) {
    final ruta = widget.ruta;
    if (ruta == null) return;

    _controlador.analizar(
      sha256: widget.sha256,
      ruta: ruta,
      borrarAlTerminar: widget.borrarAlTerminar,
      repetir: repetir,
    );
  }

  String _textoDe(EtapaEnLinea etapa) {
    switch (etapa) {
      case EtapaEnLinea.revisando:
        return 'Revisando el archivo...';
      case EtapaEnLinea.subiendo:
        return 'Subiendo el archivo...';
      case EtapaEnLinea.analizando:
        return 'Analizando, puede tardar un minuto...';
    }
  }

  List<Widget> _construirCuerpo() {
    final etapa = _controlador.etapaDe(widget.sha256);
    final resultado = _controlador.resultadoDe(widget.sha256);
    final error = _controlador.errorDe(widget.sha256);

    return [
      if (etapa != null)
        Row(
          children: [
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 12),
            Expanded(child: _Nota(_textoDe(etapa))),
          ],
        ),
      if (etapa == null && resultado != null)
        _ResumenAnalisis(resultado: resultado),
      if (etapa == null && error != null) ...[
        Text(
          error,
          style: const TextStyle(
            fontSize: 13,
            height: 1.4,
            color: Colores.peligro,
          ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _analizar(repetir: true),
          icon: const Icon(Icons.refresh, size: 18),
          label: const Text('Reintentar'),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controlador,
      builder: (context, _) {
        if (!_controlador.disponible || widget.ruta == null) {
          return const SizedBox.shrink();
        }

        final contenido = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'ANÁLISIS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
                color: Colores.textoPrincipal,
              ),
            ),
            const SizedBox(height: 12),
            ..._construirCuerpo(),
          ],
        );

        if (widget.compacta) return contenido;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: TemaAplicacion.decoracionTarjeta,
          child: contenido,
        );
      },
    );
  }
}

class _ResumenAnalisis extends StatelessWidget {
  const _ResumenAnalisis({required this.resultado});

  static const int _maximoVisibles = 3;

  final ResultadoVirusTotal resultado;

  bool get _sinDatos => resultado.totalMotores == 0;

  NivelRiesgo get _nivel {
    if (resultado.maliciosos >= ResultadoVirusTotal.umbralAlto) {
      return NivelRiesgo.alto;
    }
    if (resultado.tieneDetecciones) return NivelRiesgo.medio;
    return NivelRiesgo.bajo;
  }

  String get _titulo {
    final total = resultado.totalMotores;
    if (_sinDatos) return 'No se pudo analizar este archivo';
    if (resultado.maliciosos > 0) {
      return '${resultado.maliciosos} de $total antivirus lo marcan como peligroso';
    }
    if (resultado.sospechosos > 0) {
      return '${resultado.sospechosos} de $total antivirus lo ven sospechoso';
    }
    return 'Ningún antivirus lo marcó como peligroso';
  }

  Widget _construirDeteccion(DeteccionAntivirus deteccion) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text.rich(
        TextSpan(
          style: const TextStyle(
            fontSize: 13,
            height: 1.4,
            color: Colores.textoSecundario,
          ),
          children: [
            TextSpan(
              text: deteccion.antivirus,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Colores.textoPrincipal,
              ),
            ),
            if (deteccion.amenaza.isNotEmpty)
              TextSpan(text: ': ${deteccion.amenaza}'),
          ],
        ),
      ),
    );
  }

  List<Widget> _construirDetalles() {
    if (_sinDatos) return const [];

    if (!resultado.tieneDetecciones) {
      return [
        const SizedBox(height: 6),
        _Nota('Lo revisaron ${resultado.totalMotores} antivirus.'),
      ];
    }

    final detecciones = resultado.detecciones;
    final restantes = detecciones.length - _maximoVisibles;

    return [
      const SizedBox(height: 6),
      for (final deteccion in detecciones.take(_maximoVisibles))
        _construirDeteccion(deteccion),
      if (restantes > 0) ...[
        const SizedBox(height: 6),
        _Nota('y $restantes más.'),
      ],
      const SizedBox(height: 10),
      Text(
        'Por qué puede ser peligroso: ${ExplicadorAmenazas.explicar(detecciones)}.',
        style: const TextStyle(
          fontSize: 13,
          height: 1.4,
          color: Colores.textoPrincipal,
        ),
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final nivel = _nivel;
    final color = _sinDatos ? Colores.textoSecundario : nivel.color;
    final icono = _sinDatos ? Icons.help_outline : nivel.icono;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icono, size: 20, color: Colores.fondo),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _titulo,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colores.textoPrincipal,
                ),
              ),
            ),
          ],
        ),
        ..._construirDetalles(),
      ],
    );
  }
}

class _Nota extends StatelessWidget {
  const _Nota(this.texto);

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Text(
      texto,
      style: const TextStyle(
        fontSize: 13,
        height: 1.4,
        color: Colores.textoSecundario,
      ),
    );
  }
}