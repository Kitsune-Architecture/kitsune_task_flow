import 'package:flutter_test/flutter_test.dart';

import 'file_readers_architecture.dart';
import 'scan_architecture.dart';

/// **interface/ enseña un archivo del disco solo donde lo declara** (§4.5): una
/// prueba de Flutter. Que cada paquete de fuera se use en la capa de su trabajo
/// lo comprueba la herramienta de la Base (`kitsune_architecture_test.dart`).
void main() {
  final files = ScanArchitecture.files();

  test('§4.5 · interface/ enseña un archivo del disco solo en un archivo '
      'declarado', () {
    final reads = RegExp(
      r'\b(Image\.file|FileImage|ImmutableBuffer\.fromFilePath)\b',
    );
    final readers = {
      for (final file in files)
        if (file.layer == 'interface' && reads.hasMatch(file.codeWithoutText))
          file.path,
    };

    expect(
      readers.difference(fileReadersArchitecture.keys.toSet()).toList()..sort(),
      isEmpty,
      reason:
          'Enseñan un archivo del disco sin estar declarados: la ruta la da '
          'core/, y el archivo se declara en fileReadersArchitecture con su '
          'porqué.',
    );
    expect(
      fileReadersArchitecture.keys.toSet().difference(readers).toList()..sort(),
      isEmpty,
      reason:
          'Declarados en fileReadersArchitecture que ya no enseñan un '
          'archivo: bórralos.',
    );
  });
}
