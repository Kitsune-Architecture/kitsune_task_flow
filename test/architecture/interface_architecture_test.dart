import 'package:flutter_test/flutter_test.dart';
import 'package:kitsune_check_dart/kitsune_check_dart.dart';

import 'exceptions_architecture.dart';

/// **Business logic in the interface** (§4.4; cases F13 and F18 of Kitsune for
/// screens): **a file of the interface that builds a data rule of the domain,
/// or transforms it** with `copyWith` or `with…`, **is editing the data**, and
/// that belongs to the core. Reading it, comparing it or painting it does not.
/// **Nor calling a query or building a request**, which are the ones the
/// inventory of `kitsune.json` classifies so.
///
/// How it is seen is known by the tool, which is the one that reads the
/// inventory; here it is asked for it, because it is a test of the form and not
/// a rule of the Base.
void main() {
  test(
    'Business · the interface neither builds nor transforms the data rules',
    () {
      expectRuleArchitecture('Business', {
        for (final fault in businessInInterfaceIn(Project.load('.')))
          'Business · ${fault.shown}',
      });
    },
  );
}
