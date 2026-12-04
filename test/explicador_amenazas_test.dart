import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_tarea/modelos/resultado_virustotal.dart';
import 'package:sistema_tarea/servicios/explicador_amenazas.dart';

DeteccionAntivirus _deteccion(String amenaza) {
  return DeteccionAntivirus(
    antivirus: 'Motor',
    amenaza: amenaza,
    sospechosa: false,
  );
}

void main() {
  String explicar(List<String> amenazas) {
    return ExplicadorAmenazas.explicar(amenazas.map(_deteccion));
  }

  test('reconoce el ransomware', () {
    expect(
      explicar(['Android.Ransom.Locker']),
      'bloquear el teléfono para pedir dinero',
    );
  });

  test('reconoce el robo de datos bancarios', () {
    expect(
      explicar(['Android.Banker.Agent']),
      'robar datos de tus cuentas o tarjetas',
    );
  });

  test('reconoce el espionaje', () {
    expect(explicar(['Android/Spy.Agent']), 'espiarte');
  });

  test('reconoce los troyanos', () {
    expect(explicar(['Trojan.Agent']), 'hacerse pasar por una app normal');
  });

  test('reconoce los mineros de criptomonedas', () {
    expect(
      explicar(['Android.CoinMiner']),
      'minar criptomonedas con tu teléfono',
    );
  });

  test('usa la primera categoría que coincide cuando hay varias', () {
    expect(
      explicar(['Trojan.Banker']),
      'robar datos de tus cuentas o tarjetas',
    );
  });

  test('combina los nombres de varios motores', () {
    expect(explicar(['Foo.Bar', 'Android/Spy.Agent']), 'espiarte');
  });

  test('si no reconoce el tipo lo dice', () {
    const mensaje = 'ser una amenaza, pero no dicen de qué tipo';

    expect(explicar(['Foo.Bar']), mensaje);
    expect(explicar([]), mensaje);
  });
}
