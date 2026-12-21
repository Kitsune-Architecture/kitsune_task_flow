/// Una copia de seguridad guardada.
class BackupsDataRule {
  const BackupsDataRule._({
    required this.id,
    required this.projectId,
    required this.file,
  });

  /// Desde sus partes.
  factory BackupsDataRule.fromParts({
    required int id,
    required int projectId,
    required String file,
  }) => BackupsDataRule._(id: id, projectId: projectId, file: file);

  /// Identificador.
  final int id;

  /// Proyecto copiado.
  final int projectId;

  /// Su archivo.
  final String file;
}
