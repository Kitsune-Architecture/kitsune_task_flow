import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_task_flow/configs/configs.dart';

/// **Una versión, dicha en varios sitios, tiene que decir lo mismo**: la del
/// ejemplo en `pubspec.yaml` y en la constante que enseña la app, y la de
/// Kitsune que sigue (la de la Base y la de Kitsune para pantallas) en
/// `kitsune.json` y en los dos README.
void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();

  String field(String pattern) =>
      RegExp(pattern, multiLine: true).firstMatch(pubspec)!.group(1)!;

  test('la versión de la app es la de pubspec.yaml', () {
    expect(
      AppConstantConfig.applicationVersion,
      field(r'^version:\s*([\d.]+)'),
    );
  });

  test('los README dicen las versiones de Kitsune de kitsune.json', () {
    // La de la Base, en `base`; la de pantallas, que es una forma
    // recomendada, en la nota de interface/.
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
        reason: '$readme no dice la versión $spec',
      );
      expect(
        text,
        contains('$implementation $screens</b>'),
        reason: '$readme no dice $implementation $screens',
      );
    }
  });
}
