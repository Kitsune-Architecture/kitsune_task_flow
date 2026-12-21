/// **Las tareas que se terminaron de una vez, y si quedó su copia.** La copia
/// puede fallar sin deshacer lo demás, y este dato lo dice (§5.8.2).
class FinishedTasksDataRule {
  const FinishedTasksDataRule._({required this.count, required this.hasBackup});

  /// Desde sus partes.
  factory FinishedTasksDataRule.fromParts({
    required int count,
    required bool hasBackup,
  }) => FinishedTasksDataRule._(count: count, hasBackup: hasBackup);

  /// Cuántas estaban pendientes y se terminaron.
  final int count;

  /// Si se guardó la copia.
  final bool hasBackup;
}
