import 'package:kitsune_task_flow/core/rules/data/data_rules.dart';
import 'package:kitsune_task_flow/core/rules/responses/responses_rules.dart';

/// Contrato de las copias de seguridad.
abstract class BackupsServiceRule {
  /// Hace la copia de un proyecto y da su comprobante.
  Future<ResponseRule<GuardedBackupsDataRule>> guard(int projectId);

  /// Quita las que sobran. Dice cuántas.
  Future<ResponseRule<int>> prune();
}
