import 'package:kitsune_task_flow/core/core.dart';

// #region helper
/// **The sentence of a failure**, written by the interface (§5.3).
///
/// `core/` says **why** it failed: with the type of the failure (a refined one
/// carries its data in its fields) or with **the code of its domain**. Here it
/// is resolved **first by the refined type, then by the code and last by the
/// general sentence of each of the five types**, which is what a failure
/// without a key says. The `switch`es are exhaustive: a new code without its
/// sentence does not compile.
///
/// **`message` is never read**: it is technical, for the log.
abstract final class FailuresHelperShared {
  /// What the person is told about [failure].
  static String sentence(FailuresResponseRule failure) {
    if (_withData(failure) case final said?) {
      return said;
    }
    if (failure.key case final key?) {
      if (ofKey(key) case final said?) {
        return said;
      }
    }
    return general(failure);
  }

  /// The sentence of [key], or `null` if no domain declares it.
  static String? ofKey(KeyFailuresResponseRule key) => switch (key) {
    KeyProjectsDataRule() => _projects(key),
    KeyTasksDataRule() => _tasks(key),
    _ => null,
  };

  /// The general sentence of each type: what a failure without a key says.
  static String general(FailuresResponseRule failure) => switch (failure) {
    NotFoundFailuresResponseRule() => 'Lo que se busca ya no está.',
    ValidationFailuresResponseRule() => 'Hay un dato que no es válido.',
    ConflictFailuresResponseRule() => 'Ahora mismo no se puede hacer.',
    UnauthorizedFailuresResponseRule() => 'No hay permiso para hacerlo.',
    InfrastructureFailuresResponseRule() =>
      'No se pudieron leer o guardar los datos.',
  };

  /// The sentences of the refined types, which carry data.
  static String? _withData(FailuresResponseRule failure) => switch (failure) {
    TooLongValidationFailuresResponseRule(:final key, :final limit) =>
      switch (key) {
        KeyProjectsDataRule.nameTooLong =>
          'Un nombre no pasa de $limit caracteres.',
        KeyTasksDataRule.titleTooLong =>
          'Un título no pasa de $limit caracteres.',
        _ => 'Es demasiado largo: no pasa de $limit caracteres.',
      },
    _ => null,
  };

  static String _projects(KeyProjectsDataRule key) => switch (key) {
    KeyProjectsDataRule.notFound => 'El proyecto ya no existe.',
    KeyProjectsDataRule.nameEmpty => 'Un proyecto necesita un nombre.',
    KeyProjectsDataRule.nameTooLong => 'El nombre es demasiado largo.',
    KeyProjectsDataRule.nameTaken => 'Ya hay un proyecto con ese nombre.',
    KeyProjectsDataRule.wrongBackup => 'La copia es de otro proyecto.',
  };

  static String _tasks(KeyTasksDataRule key) => switch (key) {
    KeyTasksDataRule.notFound => 'La tarea ya no existe.',
    KeyTasksDataRule.titleEmpty => 'Una tarea necesita un título.',
    KeyTasksDataRule.titleTooLong => 'El título es demasiado largo.',
  };
}

// #endregion helper
