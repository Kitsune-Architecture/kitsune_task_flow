import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';

/// The pure business rules of the domain of projects (R41).
///
/// No state, no `infra/` and no universal response: it receives simple values
/// and returns simple values and data rules of its domain. Only the service use
/// consults it (R42), and decides which response comes out of what the policy
/// worked out.
abstract final class ProjectsPolicyRule {
  /// Maximum length of the name of a project.
  ///
  /// The table limits it too, but there a long name would be an infrastructure
  /// failure. Deciding it here makes it a validation with its own key.
  static const int nameMaxLength = 120;

  /// The name as it is kept: no spaces around it.
  static String normalizedName(String name) => name.trim();

  /// Why an already normalized name cannot be used, or `null` if it can.
  ///
  /// It returns **the key**, never a sentence: what the person is told is
  /// decided by the interface (§5.3).
  static KeyProjectsDataRule? nameProblem(String name) {
    if (name.isEmpty) {
      return KeyProjectsDataRule.nameEmpty;
    }
    if (name.length > nameMaxLength) {
      return KeyProjectsDataRule.nameTooLong;
    }
    return null;
  }

  /// Whether the backup is the one of this project.
  static bool isBackupOf(int id, {required int copied}) => copied == id;
}
