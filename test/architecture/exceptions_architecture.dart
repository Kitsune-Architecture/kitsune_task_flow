import 'package:flutter_test/flutter_test.dart';

/// **The known breaches** of the architecture rules (§8.4).
///
/// Each entry is `'<rule> · <file> · <what>'`, **with the work that will solve
/// it written beside it**, in a comment. A project that adopts Kitsune with
/// existing code starts with this list full; **it can only be emptied**: a new
/// fault makes the test fail, and so does an exception that no longer holds, so
/// that it is deleted.
///
/// The example starts with it empty: it has nothing to declare.
const Set<String> exceptionsArchitecture = {};

/// Compares what a rule found with what the list declares for it.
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
      'NEW faults of $rule: they are fixed in this work, or, if they do not '
      'fit in it, declared in exceptionsArchitecture with the work that will '
      'solve them.',
    ),
  );
  final gone = declared.difference(found).toList()..sort();
  expect(
    gone,
    isEmpty,
    reason: listedArchitecture(
      gone,
      'Exceptions of $rule that no longer hold: they are fixed. Delete them from '
      'exceptionsArchitecture: the list can only be emptied.',
    ),
  );
}

/// For the rules that **start without a list**: any fault is a breach.
void expectNoFaultsArchitecture(String rule, Set<String> found) =>
    expectNoneArchitecture(
      found,
      'Faults of $rule: this rule accepts no exceptions.',
    );

/// **That [found] is empty**, and if not, the [message] with the whole list.
void expectNoneArchitecture(Iterable<String> found, String message) {
  final list = found.toList()..sort();
  expect(list, isEmpty, reason: listedArchitecture(list, message));
}

/// **The message, with the whole list**: when showing what it found, the test
/// only writes the first 24 of a long list, and the rest is seen as `...`. In
/// the message they all go, with how many there are.
String listedArchitecture(List<String> found, String message) =>
    '$message\n${found.length} in total:\n${found.join('\n')}';
