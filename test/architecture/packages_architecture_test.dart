import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'packages_architecture.dart';
import 'scan_architecture.dart';

/// **Cada paquete de fuera, en la capa de su trabajo** (§4.5, §8.4). En
/// `rules/` lo dice R31 (`dependencies_architecture_test.dart`).
void main() {
  final files = ScanArchitecture.files();

  test('§4.5 · cada paquete de fuera está declarado y se importa en sus '
      'capas', () {
    final found = <String>{};

    for (final file in files) {
      for (final (_, uri) in file.importLines) {
        if (uri.startsWith(ScanArchitecture.package) ||
            !(uri.startsWith('package:') || uri.startsWith('dart:'))) {
          continue;
        }
        final name = packageOfArchitecture(uri);
        final layer = layerOfArchitecture(uri);
        if (layer == null) {
          found.add('§4.5 · ${file.path} · $name: sin declarar');
        } else if (!file.path.startsWith('lib/core/rules/') &&
            !mayImportArchitecture(file.path, layer)) {
          found.add('§4.5 · ${file.path} · $name (${layer.name})');
        }
      }
    }

    expectRuleArchitecture('§4.5', found);
  });

  test('§4.5 · cada paquete declarado se importa en algún sitio', () {
    final used = {
      for (final file in files)
        for (final (_, uri) in file.importLines) packageOfArchitecture(uri),
    };

    expect(
      packagesArchitecture.keys.where((name) => !used.contains(name)).toList(),
      isEmpty,
      reason:
          'Paquetes declarados que nadie importa: bórralos de '
          'packagesArchitecture.',
    );
  });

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
