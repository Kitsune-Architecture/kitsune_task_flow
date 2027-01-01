import 'dart:developer' as developer;

/// The log of failures: what the error boundary of a service catches is kept
/// here and **does not travel** in the failure (§5.3, §7.6).
///
/// Domain `log` of the structure `console/`: it writes to the log of the
/// process (`dart:developer`), which is read in the debug console. A project
/// that needs to keep it on disk changes only this file.
class LogConsoleInfra {
  LogConsoleInfra._();

  /// Single instance.
  static final LogConsoleInfra instance = LogConsoleInfra._();

  /// Logs an error caught at the error boundary of [domain].
  void error(String domain, Object error, StackTrace stack) => developer.log(
    '$error',
    name: 'kitsune_task_flow.$domain',
    level: 1000,
    error: error,
    stackTrace: stack,
  );
}
