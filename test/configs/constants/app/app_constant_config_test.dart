import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_task_flow/configs/configs.dart';

/// **Una versión, dicha en varios sitios, tiene que decir lo mismo**: la del
/// ejemplo en `pubspec.yaml` y en la constante que enseña la app, y la de
/// Kitsune que implementa en `pubspec.yaml` y en los dos README.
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

  test('los README dicen la versión de Kitsune de pubspec.yaml', () {
    final spec = field(r'^\s+spec:\s*"?([\d.]+)"?');

    for (final readme in ['README.md', 'README.es.md']) {
      expect(
        File(readme).readAsStringSync(),
        contains('Kitsune Architecture $spec</b>'),
        reason: '$readme no dice la versión $spec',
      );
    }
  });
}
