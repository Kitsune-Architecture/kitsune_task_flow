import 'package:flutter_test/flutter_test.dart';

/// **Los incumplimientos conocidos** de las reglas de arquitectura (§8.4).
///
/// Cada entrada es `'<regla> · <archivo> · <qué>'`, **con el trabajo que la
/// resolverá escrito al lado**, en un comentario. Un proyecto que adopta
/// Kitsune con código previo nace con esta lista llena; **solo puede
/// vaciarse**: una falta nueva hace fallar la prueba, y una excepción que ya no
/// se cumple, también, para que se borre.
///
/// El ejemplo nace con ella vacía: no tiene nada que declarar.
const Set<String> exceptionsArchitecture = {};

/// Compara lo que encontró una regla con lo que la lista declara para ella.
void expectRuleArchitecture(String rule, Set<String> found) {
  final declared = {
    for (final entry in exceptionsArchitecture)
      if (entry.startsWith('$rule · ')) entry,
  };

  final fresh = found.difference(declared).toList()..sort();
  expect(
    fresh,
    isEmpty,
    reason: listedArchitecture(
      fresh,
      'Faltas NUEVAS de $rule: se corrigen en este trabajo, o, si no cabe en '
      'él, se declaran en exceptionsArchitecture con el trabajo que las '
      'resolverá.',
    ),
  );
  final gone = declared.difference(found).toList()..sort();
  expect(
    gone,
    isEmpty,
    reason: listedArchitecture(
      gone,
      'Excepciones de $rule que ya no se dan: están corregidas. Bórralas de '
      'exceptionsArchitecture: la lista solo puede vaciarse.',
    ),
  );
}

/// Para las reglas que **nacen sin lista**: cualquier falta es un incumplimiento.
void expectNoFaultsArchitecture(String rule, Set<String> found) =>
    expectNoneArchitecture(
      found,
      'Faltas de $rule: esta regla no admite excepciones.',
    );

/// **Que [found] esté vacío**, y si no, el [message] con la lista entera.
void expectNoneArchitecture(Iterable<String> found, String message) {
  final list = found.toList()..sort();
  expect(list, isEmpty, reason: listedArchitecture(list, message));
}

/// **El mensaje, con la lista entera**: al enseñar lo que encontró, la prueba
/// solo escribe los 24 primeros de una lista larga, y el resto se ve como
/// `...`. En el mensaje van todos, con cuántos son.
String listedArchitecture(List<String> found, String message) =>
    '$message\n${found.length} en total:\n${found.join('\n')}';
