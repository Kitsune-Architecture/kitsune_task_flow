import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';

/// Las reglas puras de las copias.
abstract final class BackupsPolicyRule {
  /// Cuántas se guardan.
  static const int kept = 3;

  /// Las que sobran, de [all], ordenadas de la más vieja a la más nueva.
  static List<BackupsDataRule> expired(List<BackupsDataRule> all) =>
      all.length <= kept ? const [] : all.sublist(0, all.length - kept);
}
