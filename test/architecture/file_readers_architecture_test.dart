import 'package:flutter_test/flutter_test.dart';

import 'file_readers_architecture.dart';
import 'scan_architecture.dart';

/// **interface/ shows a file of the disk only where it declares it** (§4.5): a
/// test of Flutter. That each outside package is used in the layer of its work
/// is checked by the tool of the Base (`kitsune_architecture_test.dart`).
void main() {
  final files = ScanArchitecture.files();

  test('§4.5 · interface/ shows a file of the disk only in a declared '
      'file', () {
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
          'They show a file of the disk without being declared: the path is given by '
          'core/, and the file is declared in fileReadersArchitecture with its '
          'reason.',
    );
    expect(
      fileReadersArchitecture.keys.toSet().difference(readers).toList()..sort(),
      isEmpty,
      reason:
          'Declared in fileReadersArchitecture and no longer showing a '
          'file: delete them.',
    );
  });
}
