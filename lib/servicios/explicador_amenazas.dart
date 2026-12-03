import '../modelos/resultado_virustotal.dart';

class _TipoAmenaza {
  const _TipoAmenaza(this.palabras, this.descripcion);

  final List<String> palabras;
  final String descripcion;
}

class ExplicadorAmenazas {
  ExplicadorAmenazas._();

  static const String _sinTipo =
      'ser una amenaza, pero no dicen de qué tipo';

  static const List<_TipoAmenaza> _tipos = [
    _TipoAmenaza(
      ['ransom', 'locker'],
      'bloquear el teléfono para pedir dinero',
    ),
    _TipoAmenaza(
      ['bank', 'phish'],
      'robar datos de tus cuentas o tarjetas',
    ),
    _TipoAmenaza(
      ['spy', 'stalker', 'monitor', 'tracker', 'keylog'],
      'espiarte',
    ),
    _TipoAmenaza(
      ['smssend', 'sms', 'premium', 'fakeinst'],
      'mandar mensajes que cuestan dinero',
    ),
    _TipoAmenaza(
      ['dropper', 'downloader', 'loader'],
      'instalar otras apps sin avisarte',
    ),
    _TipoAmenaza(
      ['miner', 'coinminer'],
      'minar criptomonedas con tu teléfono',
    ),
    _TipoAmenaza(
      ['trojan', 'troj', '[trj]'],
      'hacerse pasar por una app normal',
    ),
    _TipoAmenaza(
      ['adware', 'adload', 'adsdk'],
      'llenarte de publicidad',
    ),
    _TipoAmenaza(
      ['exploit', 'rootkit', 'rooter'],
      'tomar el control del sistema',
    ),
    _TipoAmenaza(
      ['riskware', 'pua', 'pup', 'potentially', 'unwanted', 'hacktool', 'risktool'],
      'tener funciones riesgosas que no pediste',
    ),
    _TipoAmenaza(
      ['heur', 'generic', 'evo-gen'],
      'ser sospechosa, aunque no es un virus conocido',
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