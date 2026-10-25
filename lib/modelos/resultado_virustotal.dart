class DeteccionAntivirus {
  const DeteccionAntivirus({
    required this.antivirus,
    required this.amenaza,
    required this.sospechosa,
  });

  final String antivirus;
  final String amenaza;
  final bool sospechosa;
}

class ResultadoVirusTotal {
  const ResultadoVirusTotal({
    required this.sha256,
    this.maliciosos = 0,
    this.sospechosos = 0,
    this.inofensivos = 0,
    this.sinDetectar = 0,
    this.detecciones = const <DeteccionAntivirus>[],
  });

  static const int umbralAlto = 5;

  final String sha256;
  final int maliciosos;
  final int sospechosos;
  final int inofensivos;
  final int sinDetectar;
  final List<DeteccionAntivirus> detecciones;

  int get totalMotores => maliciosos + sospechosos + inofensivos + sinDetectar;

  bool get tieneDetecciones => maliciosos > 0 || sospechosos > 0;
}