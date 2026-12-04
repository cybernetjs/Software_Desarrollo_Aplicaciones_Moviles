import 'package:flutter_test/flutter_test.dart';
import 'package:sistema_tarea/servicios/analizador_dominios.dart';

void main() {
  final analizador = AnalizadorDominios();

  group('AnalizadorDominios.parecenAleatorio', () {
    test('marca un dominio de letras sin vocales y todas distintas', () {
      expect(analizador.parecenAleatorio('xkqjzvbnmwplrt.com'), isTrue);
    });

    test('marca un dominio de exactamente 12 letras sin vocales', () {
      expect(analizador.parecenAleatorio('bcdfghjklmnp.net'), isTrue);
    });

    test('no distingue mayúsculas', () {
      expect(analizador.parecenAleatorio('XKQJZVBNMWPLRT.COM'), isTrue);
    });

    test('usa la etiqueta principal e ignora los subdominios', () {
      expect(analizador.parecenAleatorio('api.xkqjzvbnmwplrt.com'), isTrue);
      expect(analizador.parecenAleatorio('xkqjzvbnmwplrt.google.com'), isFalse);
    });

    test('no marca dominios cortos y conocidos', () {
      expect(analizador.parecenAleatorio('google.com'), isFalse);
      expect(analizador.parecenAleatorio('mail.google.com'), isFalse);
    });

    test('no marca palabras largas con muchas vocales', () {
      expect(analizador.parecenAleatorio('internationalization.com'), isFalse);
    });

    test('no marca letras repetidas de baja entropía', () {
      expect(analizador.parecenAleatorio('aaaaaaaaaaaaaaa.com'), isFalse);
    });

    test('ignora nombres sin dominio de nivel superior', () {
      expect(analizador.parecenAleatorio('localhost'), isFalse);
      expect(analizador.parecenAleatorio(''), isFalse);
    });
  });
}
