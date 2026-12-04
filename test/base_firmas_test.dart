import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_tarea/servicios/base_firmas.dart';

void main() {
  final huellaA = 'a1' * 32;
  final huellaB = 'b2' * 32;

  group('BaseFirmas', () {
    test('una base vacía nunca reconoce malware', () {
      const base = BaseFirmas();

      expect(base.total, 0);
      expect(base.esMalwareConocido(huellaA), isFalse);
    });

    test('reconoce huellas sin importar mayúsculas', () {
      final base = BaseFirmas({huellaA});

      expect(base.esMalwareConocido(huellaA), isTrue);
      expect(base.esMalwareConocido(huellaA.toUpperCase()), isTrue);
      expect(base.esMalwareConocido(huellaB), isFalse);
    });
  });

  group('BaseFirmas.desdeTexto', () {
    test('lee una huella por línea e ignora comentarios y líneas vacías', () {
      final base = BaseFirmas.desdeTexto(
        '# Lista de prueba\n'
        '\n'
        '$huellaA  # Amenaza uno\n'
        '${huellaB.toUpperCase()}\r\n'
        'esto no es una huella\n'
        '1234\n',
      );

      expect(base.total, 2);
      expect(base.esMalwareConocido(huellaA), isTrue);
      expect(base.esMalwareConocido(huellaB), isTrue);
    });

    test('un texto sin huellas válidas da una base vacía', () {
      final base = BaseFirmas.desdeTexto('# solo comentarios\n\n');

      expect(base.total, 0);
    });

    test('no repite huellas duplicadas', () {
      final base = BaseFirmas.desdeTexto('$huellaA\n$huellaA\n');

      expect(base.total, 1);
    });
  });
}
