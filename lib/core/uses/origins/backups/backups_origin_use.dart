import 'package:kitsune_task_flow/core/infra/infra_core.dart';

/// La fila de una copia, sin transformar.
class BackupsOriginUse {
  /// Constructor.
  const BackupsOriginUse({
    required this.id,
    required this.projectId,
    required this.file,
  });

  /// De la fila.
  factory BackupsOriginUse.fromRow(Backup row) =>
      BackupsOriginUse(id: row.id, projectId: row.projectId, file: row.file);

  /// Identificador.
  final int id;

  /// Proyecto copiado.
  final int projectId;

  /// Archivo.
  final String file;
}
