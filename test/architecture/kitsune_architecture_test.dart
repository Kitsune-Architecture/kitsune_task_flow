// **The Base of Kitsune, checked by its tool** (§8.4): all its rules, against
// the code of lib/, the map of interface/ and the lists of kitsune.json. What
// does not pass comes out written, rule by rule, with each fault.
//
// The other tests of this folder are the project's: the ones Kitsune for
// screens recommends and the ones of its technology.
import 'package:kitsune_check_dart/kitsune_check_dart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the project follows Kitsune Architecture', () {
    expect(runCommand(['.'], rules: baseRules, tool: 'kitsune_check_dart'), 0);
  });
}
