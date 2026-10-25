import '../modelos/resultado_virustotal.dart';

class _TipoAmenaza {
  const _TipoAmenaza(this.palabras, this.descripcion);

  final List<String> palabras;
  final String descripcion;
}

class ExplicadorAmenazas {
  ExplicadorAmenazas._();

  static const String _sinTipo =
      'lo marcan como amenaza, pero no dicen de qué tipo';

  static const List<_TipoAmenaza> _tipos = [
    _TipoAmenaza(
      ['ransom', 'locker'],
      'puede bloquear el teléfono o tus archivos para pedir dinero',
    ),
    _TipoAmenaza(
      ['bank', 'phish'],
      'puede intentar robar datos de tus cuentas o tarjetas',
    ),
    _TipoAmenaza(
      ['spy', 'stalker', 'monitor', 'tracker', 'keylog'],
      'puede espiar lo que haces en el teléfono',
    ),
    _TipoAmenaza(
      ['smssend', 'sms', 'premium', 'fakeinst'],
      'puede mandar mensajes que te cuesten dinero',
    ),
    _TipoAmenaza(
      ['dropper', 'downloader', 'loader'],
      'puede descargar e instalar otras apps sin avisarte',
    ),
    _TipoAmenaza(
      ['miner', 'coinminer'],
      'puede usar tu teléfono para minar criptomonedas',
    ),
    _TipoAmenaza(
      ['trojan', 'troj', '[trj]'],
      'puede hacerse pasar por una app normal y hacer cosas a escondidas',
    ),
    _TipoAmenaza(
      ['adware', 'adload', 'adsdk'],
      'puede llenarte de publicidad molesta',
    ),
    _TipoAmenaza(
      ['exploit', 'rootkit', 'rooter'],
      'puede intentar tomar el control del sistema',
    ),
    _TipoAmenaza(
      ['riskware', 'pua', 'pup', 'potentially', 'unwanted', 'hacktool', 'risktool'],
      'trae funciones riesgosas o que tú no pediste',
    ),
    _TipoAmenaza(
      ['heur', 'generic', 'evo-gen'],
      'se comporta de forma sospechosa, aunque no es un virus ya conocido',
    ),
  ];

  static String explicar(Iterable<DeteccionAntivirus> detecciones) {
    final nombres = detecciones
        .map((deteccion) => deteccion.amenaza.toLowerCase())
        .join(' ');

    for (final tipo in _tipos) {
      if (tipo.palabras.any((palabra) => nombres.contains(palabra))) {
        return tipo.descripcion;
      }
    }
    return _sinTipo;
  }
}