class BaseFirmas {
  const BaseFirmas([this._hashesConocidos = const <String>{}]);

  /// Lee una lista de huellas SHA-256, una por línea.
  /// Todo lo que va después de `#` se ignora y las líneas que no son una
  /// huella válida de 64 caracteres hexadecimales se descartan.
  factory BaseFirmas.desdeTexto(String texto) {
    final huellas = <String>{};
    for (final linea in texto.split('\n')) {
      final limpia = linea.split('#').first.trim().toLowerCase();
      if (_formatoHuella.hasMatch(limpia)) huellas.add(limpia);
    }
    return BaseFirmas(huellas);
  }

  static final RegExp _formatoHuella = RegExp(r'^[a-f0-9]{64}$');

  final Set<String> _hashesConocidos;

  int get total => _hashesConocidos.length;

  bool esMalwareConocido(String sha256) {
    return _hashesConocidos.contains(sha256.toLowerCase());
  }
}
