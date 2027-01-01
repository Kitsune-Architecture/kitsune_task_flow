import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// **Why an operation of the domain of projects failed** (§5.3).
///
/// It is the key of a failure when the only thing that changes is the sentence:
/// the interface resolves it with an exhaustive `switch`, so a new code without
/// its sentence does not compile. **It is not a sentence**: what the person is
/// told is decided by the interface.
enum KeyProjectsDataRule implements KeyFailuresResponseRule {
  /// There is no project with that id.
  notFound,

  /// The name is empty once its spaces are removed.
  nameEmpty,

  /// The name exceeds the maximum length.
  nameTooLong,

  /// There is already a project with that name.
  nameTaken,

  /// The backup belongs to another project.
  wrongBackup,
}
