import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'scan_architecture.dart';

/// **Every code of a failure has its way to the interface** (*Failures: the key
/// and the sentence*, in Kitsune for screens): one of the tests the form
/// recommends. That the interface does not read the message of a failure and
/// that a failure of `core/` carries no written text (§5.3) is checked by the
/// tool of the Base (`kitsune_architecture_test.dart`).
void main() {
  final files = ScanArchitecture.files();

  test('Failures · every code of a domain has its way to the interface', () {
    final helper = files
        .singleWhere(
          (file) => file.path.endsWith('/failures_helper_shared.dart'),
        )
        .code;

    expectNoneArchitecture(
      keysWithoutWay(files.map((file) => file.code), helper),
      'Add the enum to FailuresHelperShared.ofKey, with its sentences.',
    );
  });

  test('Failures · the rule sees what it has to see', () {
    // An enum of codes that the helper does not resolve, and one that it does.
    expect(
      keysWithoutWay([
        'enum KeyPlanetsDataRule implements KeyFailuresResponseRule {',
        'enum KeyProjectsDataRule implements KeyFailuresResponseRule {',
      ], 'KeyProjectsDataRule() => _projects(key),'),
      ['KeyPlanetsDataRule'],
    );
  });
}

/// The `enum`s of codes that the helper of the failures does not resolve.
List<String> keysWithoutWay(Iterable<String> codes, String helper) => [
  for (final code in codes)
    for (final match in RegExp(
      r'enum (Key\w+DataRule) implements KeyFailuresResponseRule',
    ).allMatches(code))
      if (!helper.contains('${match.group(1)}() =>')) match.group(1)!,
];
