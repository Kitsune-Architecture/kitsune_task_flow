import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_check_dart/kitsune_check_dart.dart';

import 'exceptions_architecture.dart';

/// **La lógica de negocio en la interfaz** (§4.4; casos F13 y F18 de Kitsune
/// para pantallas): **un archivo de la interfaz que construye un data rule del
/// dominio, o lo transforma** con `copyWith` o `with…`, **está editando el
/// dato**, y eso es del núcleo. Leerlo, compararlo o pintarlo, no. **Tampoco
/// llamar a una consulta ni construir una petición**, que son las que el
/// inventario de `kitsune.json` clasifica así.
///
/// Cómo se ve lo sabe la herramienta, que es quien lee el inventario; aquí se
/// le pide, porque es una prueba de la forma y no una regla de la Base.
void main() {
  test('Negocio · la interfaz no construye ni transforma los data rules', () {
    expectRuleArchitecture('Negocio', {
      for (final fault in businessInInterfaceIn(Project.load('.')))
        'Negocio · ${fault.shown}',
    });
  });
}
