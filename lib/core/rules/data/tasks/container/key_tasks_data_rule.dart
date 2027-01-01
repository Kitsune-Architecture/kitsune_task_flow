import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// **Why an operation of the domain of tasks failed** (§5.3).
///
/// It is the key of a failure when the only thing that changes is the sentence.
/// **It is not a sentence**: what the person is told is decided by the
/// interface.
enum KeyTasksDataRule implements KeyFailuresResponseRule {
  /// There is no task with that id.
  notFound,

  /// The title is empty once its spaces are removed.
  titleEmpty,

  /// The title exceeds the maximum length.
  titleTooLong,
}
