// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'projects_logic.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Coordinación y estado de la lista de proyectos.
///
/// Consume el `ProjectsConsumerRule` a través de su injection y traduce el
/// `ResponseRule<T>` a estados de interfaz con `.resolve()`. No decide negocio:
/// eso vive en `core/`.

@ProviderFor(ProjectsLogic)
final projectsLogicProvider = ProjectsLogicProvider._();

/// Coordinación y estado de la lista de proyectos.
///
/// Consume el `ProjectsConsumerRule` a través de su injection y traduce el
/// `ResponseRule<T>` a estados de interfaz con `.resolve()`. No decide negocio:
/// eso vive en `core/`.
final class ProjectsLogicProvider
    extends $NotifierProvider<ProjectsLogic, ProjectsLogicState> {
  /// Coordinación y estado de la lista de proyectos.
  ///
  /// Consume el `ProjectsConsumerRule` a través de su injection y traduce el
  /// `ResponseRule<T>` a estados de interfaz con `.resolve()`. No decide negocio:
  /// eso vive en `core/`.
  ProjectsLogicProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectsLogicProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectsLogicHash();

  @$internal
  @override
  ProjectsLogic create() => ProjectsLogic();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProjectsLogicState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProjectsLogicState>(value),
    );
  }
}

String _$projectsLogicHash() => r'5401a097beb1b91f6b47af95a51f6c4e61c53e9f';

/// Coordinación y estado de la lista de proyectos.
///
/// Consume el `ProjectsConsumerRule` a través de su injection y traduce el
/// `ResponseRule<T>` a estados de interfaz con `.resolve()`. No decide negocio:
/// eso vive en `core/`.

abstract class _$ProjectsLogic extends $Notifier<ProjectsLogicState> {
  ProjectsLogicState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ProjectsLogicState, ProjectsLogicState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProjectsLogicState, ProjectsLogicState>,
              ProjectsLogicState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
