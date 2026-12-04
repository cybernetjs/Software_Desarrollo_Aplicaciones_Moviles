import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_tarea/servicios/repositorio_firmas.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('carga el asset de firmas sin fallar', () async {
    final base = await RepositorioFirmas().cargar();

    expect(base.total, greaterThanOrEqualTo(0));
    expect(base.esMalwareConocido('0' * 64), isFalse);
  });
}
