// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'projects_logic_home.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Coordination and state of the list of projects.
///
/// It consumes the `ProjectsConsumerRule` through its injection and translates
/// the universal response into states with `.resolve()`. It decides no
/// business: that lives in `core/`.

@ProviderFor(ProjectsLogicHome)
final projectsLogicHomeProvider = ProjectsLogicHomeProvider._();

/// Coordination and state of the list of projects.
///
/// It consumes the `ProjectsConsumerRule` through its injection and translates
/// the universal response into states with `.resolve()`. It decides no
/// business: that lives in `core/`.
final class ProjectsLogicHomeProvider
    extends $NotifierProvider<ProjectsLogicHome, StateProjectsHome> {
  /// Coordination and state of the list of projects.
  ///
  /// It consumes the `ProjectsConsumerRule` through its injection and translates
  /// the universal response into states with `.resolve()`. It decides no
  /// business: that lives in `core/`.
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

String _$projectsLogicHomeHash() => r'44337b2e5e94259787ce6a6f393a5ca9417b6c46';

/// Coordination and state of the list of projects.
///
/// It consumes the `ProjectsConsumerRule` through its injection and translates
/// the universal response into states with `.resolve()`. It decides no
/// business: that lives in `core/`.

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
