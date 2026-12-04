import 'package:flutter/services.dart';

import 'base_firmas.dart';

class RepositorioFirmas {
  static const String _rutaAsset = 'assets/firmas_malware.txt';

  /// Carga las huellas del asset. Si no se puede leer devuelve una base vacía
  /// para que la app siga funcionando sin esta comprobación.
  Future<BaseFirmas> cargar() async {
    try {
      return BaseFirmas.desdeTexto(await rootBundle.loadString(_rutaAsset));
    } catch (_) {
      return const BaseFirmas();
    }
  }
}
