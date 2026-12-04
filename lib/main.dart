import 'package:flutter/material.dart';

import 'aplicacion.dart';
import 'servicios/repositorio_firmas.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final baseFirmas = await RepositorioFirmas().cargar();
  runApp(Aplicacion(baseFirmas: baseFirmas));
}