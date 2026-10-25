class ResultadoVirusTotal {
  const ResultadoVirusTotal({
    required this.sha256,
    this.maliciosos = 0,
    this.sospechosos = 0,
    this.inofensivos = 0,
    this.sinDetectar = 0,
  });

  static const int umbralAlto = 5;

  final String sha256;
  final int maliciosos;
  final int sospechosos;
  final int inofensivos;
  final int sinDetectar;

  int get totalMotores => maliciosos + sospechosos + inofensivos + sinDetectar;

  bool get tieneDetecciones => maliciosos > 0 || sospechosos > 0;

  String get enlace => 'https://www.virustotal.com/gui/file/$sha256';
}