import 'package:kitsune_task_flow/core/core.dart';

// #region helper
/// **La frase de un fallo**, escrita por la interfaz (§5.3).
///
/// `core/` dice **por qué** falló: con el tipo del fallo (uno refinado lleva sus
/// datos en sus campos) o con **el código de su dominio**. Aquí se resuelve
/// **primero por el tipo refinado, después por el código y al final por la frase
/// general de cada uno de los cinco tipos**, que es lo que dice un fallo sin
/// clave. Los `switch` son exhaustivos: un código nuevo sin su frase no compila.
///
/// **Nunca se lee `message`**: es técnico, para el registro.
abstract final class FailuresHelperShared {
  /// Lo que se le dice a la persona de [failure].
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

  /// La frase de [key], o `null` si ningún dominio la declara.
  static String? ofKey(KeyFailuresResponseRule key) => switch (key) {
    KeyProjectsDataRule() => _projects(key),
    KeyTasksDataRule() => _tasks(key),
    _ => null,
  };

  /// La frase general de cada tipo: lo que dice un fallo sin clave.
  static String general(FailuresResponseRule failure) => switch (failure) {
    NotFoundFailuresResponseRule() => 'Lo que se busca ya no está.',
    ValidationFailuresResponseRule() => 'Hay un dato que no es válido.',
    ConflictFailuresResponseRule() => 'Ahora mismo no se puede hacer.',
    UnauthorizedFailuresResponseRule() => 'No hay permiso para hacerlo.',
    InfrastructureFailuresResponseRule() =>
      'No se pudieron leer o guardar los datos.',
  };

  /// Las frases de los tipos refinados, que llevan datos.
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
