// **La Base de Kitsune, comprobada por su herramienta** (§8.4): todas sus
// reglas, contra el código de lib/, el mapa de interface/ y las listas de
// kitsune.json. Lo que no pasa sale escrito, regla por regla, con cada falta.
//
// Las demás pruebas de esta carpeta son las del proyecto: las que recomienda
// Kitsune para pantallas y las de su tecnología.
import 'package:kitsune_check_dart/kitsune_check_dart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el proyecto sigue Kitsune Architecture', () {
    expect(runCommand(['.'], rules: baseRules, tool: 'kitsune_check_dart'), 0);
  });
}
