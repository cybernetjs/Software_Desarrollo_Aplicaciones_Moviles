import 'package:flutter/material.dart';

import 'pantallas/pantalla_principal.dart';
import 'servicios/base_firmas.dart';
import 'tema/tema_aplicacion.dart';

class Aplicacion extends StatelessWidget {
  const Aplicacion({super.key, this.baseFirmas = const BaseFirmas()});

  final BaseFirmas baseFirmas;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Antivirus',
      debugShowCheckedModeBanner: false,
      theme: TemaAplicacion.oscuro,
      home: PantallaPrincipal(baseFirmas: baseFirmas),
    );
  }
}