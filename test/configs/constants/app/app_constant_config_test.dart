import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_task_flow/configs/configs.dart';

/// **Una versión, dicha en varios sitios, tiene que decir lo mismo**: la del
/// ejemplo en `pubspec.yaml` y en la constante que enseña la app, y la de
/// Kitsune que sigue (la de la Base y la de Kitsune para Flutter) en
/// `pubspec.yaml` y en los dos README.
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

  test('los README dicen las versiones de Kitsune de pubspec.yaml', () {
    final spec = field(r'^\s+spec:\s*"?([\d.]+)"?');
    final flutter = field(r'^\s+flutter:\s*"?([\d.]+)"?');

    for (final (readme, implementation) in [
      ('README.md', 'Kitsune for Flutter'),
      ('README.es.md', 'Kitsune para Flutter'),
    ]) {
      final text = File(readme).readAsStringSync();
      expect(
        text,
        contains('Kitsune Architecture $spec</b>'),
        reason: '$readme no dice la versión $spec',
      );
      expect(
        text,
        contains('$implementation $flutter</b>'),
        reason: '$readme no dice $implementation $flutter',
      );
    }
  });
}
