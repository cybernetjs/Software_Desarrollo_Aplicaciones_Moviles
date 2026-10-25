class ConfiguracionVirusTotal {
  ConfiguracionVirusTotal._();

  static const String clave = String.fromEnvironment('VT_API_KEY');

  static bool get disponible => clave.isNotEmpty;
}