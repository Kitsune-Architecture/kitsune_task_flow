/// **Comprobante** (R48): el proyecto [projectId] tiene su copia hecha. Solo lo
/// construye el dominio de las copias.
class GuardedBackupsDataRule {
  const GuardedBackupsDataRule._({required this.projectId});

  /// Lo emite el service de las copias.
  factory GuardedBackupsDataRule.fromParts({required int projectId}) =>
      GuardedBackupsDataRule._(projectId: projectId);

  /// Proyecto copiado.
  final int projectId;
}
