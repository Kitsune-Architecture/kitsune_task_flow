import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_task_flow/configs/configs.dart';

/// **A version, said in several places, has to say the same**: that of the
/// example in `pubspec.yaml` and in the constant the app shows, and that of the
/// Kitsune it follows (the one of the Base and the one of Kitsune for screens)
/// in `kitsune.json` and in the two READMEs.
void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();

  String field(String pattern) =>
      RegExp(pattern, multiLine: true).firstMatch(pubspec)!.group(1)!;

  test('the version of the app is the one in pubspec.yaml', () {
    expect(
      AppConstantConfig.applicationVersion,
      field(r'^version:\s*([\d.]+)'),
    );
  });

  test('the READMEs say the versions of Kitsune in kitsune.json', () {
    // That of the Base, in `base`; that of screens, which is a recommended
    // form, in the note of interface/.
    final kitsune =
        jsonDecode(File('kitsune.json').readAsStringSync())
            as Map<String, Object?>;
    final spec = kitsune['base']! as String;
    final note =
        (kitsune['interface']! as Map<String, Object?>)['note']! as String;
    final screens = RegExp(
      r'Kitsune for screens (\d+(?:\.\d+)*)',
    ).firstMatch(note)!.group(1)!;

    for (final (readme, implementation) in [
      ('README.md', 'Kitsune for screens'),
      ('README.es.md', 'Kitsune para pantallas'),
    ]) {
      final text = File(readme).readAsStringSync();
      expect(
        text,
        contains('Kitsune Architecture $spec</b>'),
        reason: '$readme does not say the version $spec',
      );
      expect(
        text,
        contains('$implementation $screens</b>'),
        reason: '$readme does not say $implementation $screens',
      );
    }
  });
}
