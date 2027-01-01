import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';

/// The pure business rules of the domain of tasks (R41).
///
/// Only the service use consults it (R42).
abstract final class TasksPolicyRule {
  /// Maximum length of the title of a task.
  static const int titleMaxLength = 200;

  /// The title as it is kept: no spaces around it.
  static String normalizedTitle(String title) => title.trim();

  /// Why an already normalized title cannot be used, or `null` if it can.
  static KeyTasksDataRule? titleProblem(String title) {
    if (title.isEmpty) {
      return KeyTasksDataRule.titleEmpty;
    }
    if (title.length > titleMaxLength) {
      return KeyTasksDataRule.titleTooLong;
    }
    return null;
  }
}
