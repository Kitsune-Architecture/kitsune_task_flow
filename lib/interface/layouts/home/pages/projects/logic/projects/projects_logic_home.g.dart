// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'projects_logic_home.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Coordinación y estado de la lista de proyectos.
///
/// Consume el `ProjectsConsumerRule` por su injection y traduce la respuesta
/// universal a estados con `.resolve()`. No decide negocio: eso vive en `core/`.

@ProviderFor(ProjectsLogicHome)
final projectsLogicHomeProvider = ProjectsLogicHomeProvider._();

/// Coordinación y estado de la lista de proyectos.
///
/// Consume el `ProjectsConsumerRule` por su injection y traduce la respuesta
/// universal a estados con `.resolve()`. No decide negocio: eso vive en `core/`.
final class ProjectsLogicHomeProvider
    extends $NotifierProvider<ProjectsLogicHome, StateProjectsHome> {
  /// Coordinación y estado de la lista de proyectos.
  ///
  /// Consume el `ProjectsConsumerRule` por su injection y traduce la respuesta
  /// universal a estados con `.resolve()`. No decide negocio: eso vive en `core/`.
  ProjectsLogicHomeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'projectsLogicHomeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$projectsLogicHomeHash();

  @$internal
  @override
  ProjectsLogicHome create() => ProjectsLogicHome();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StateProjectsHome value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StateProjectsHome>(value),
    );
  }
}

String _$projectsLogicHomeHash() => r'35339ce00d06e6efddf3285afa40902be022bc93';

/// Coordinación y estado de la lista de proyectos.
///
/// Consume el `ProjectsConsumerRule` por su injection y traduce la respuesta
/// universal a estados con `.resolve()`. No decide negocio: eso vive en `core/`.

abstract class _$ProjectsLogicHome extends $Notifier<StateProjectsHome> {
  StateProjectsHome build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<StateProjectsHome, StateProjectsHome>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StateProjectsHome, StateProjectsHome>,
              StateProjectsHome,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
