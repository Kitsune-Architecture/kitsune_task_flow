import 'dart:developer' as developer;

/// El registro de fallos: lo que la frontera de error de un service captura se
/// guarda aquí y **no viaja** en el fallo (§5.3, §7.6).
///
/// Dominio `log` de la Estructura `console/`: escribe en el registro del
/// proceso (`dart:developer`), que se lee en la consola de depuración. Un
/// proyecto que necesite guardarlo en disco cambia solo este archivo.
class LogConsoleInfra {
  LogConsoleInfra._();

  /// Instancia única.
  static final LogConsoleInfra instance = LogConsoleInfra._();

  /// Registra un error capturado en la frontera de error de [domain].
  void error(String domain, Object error, StackTrace stack) => developer.log(
    '$error',
    name: 'kitsune_task_flow.$domain',
    level: 1000,
    error: error,
    stackTrace: stack,
  );
}
