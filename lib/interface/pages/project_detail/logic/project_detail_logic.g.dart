// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_detail_logic.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Coordinación y estado del detalle. Logic propia de la página (co-locada).
/// Es un family: depende del `projectId` que recibe en `build`.

@ProviderFor(ProjectDetailLogic)
final projectDetailLogicProvider = ProjectDetailLogicFamily._();

/// Coordinación y estado del detalle. Logic propia de la página (co-locada).
/// Es un family: depende del `projectId` que recibe en `build`.
final class ProjectDetailLogicProvider
    extends $NotifierProvider<ProjectDetailLogic, ProjectDetailLogicState> {
  /// Coordinación y estado del detalle. Logic propia de la página (co-locada).
  /// Es un family: depende del `projectId` que recibe en `build`.
  ProjectDetailLogicProvider._({
    required ProjectDetailLogicFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'projectDetailLogicProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$projectDetailLogicHash();

  @override
  String toString() {
    return r'projectDetailLogicProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ProjectDetailLogic create() => ProjectDetailLogic();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ProjectDetailLogicState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ProjectDetailLogicState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ProjectDetailLogicProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$projectDetailLogicHash() =>
    r'fd7f201cb62ed1ab36882a8dfdd2dd93ee3ac829';

/// Coordinación y estado del detalle. Logic propia de la página (co-locada).
/// Es un family: depende del `projectId` que recibe en `build`.

final class ProjectDetailLogicFamily extends $Family
    with
        $ClassFamilyOverride<
          ProjectDetailLogic,
          ProjectDetailLogicState,
          ProjectDetailLogicState,
          ProjectDetailLogicState,
          int
        > {
  ProjectDetailLogicFamily._()
    : super(
        retry: null,
        name: r'projectDetailLogicProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Coordinación y estado del detalle. Logic propia de la página (co-locada).
  /// Es un family: depende del `projectId` que recibe en `build`.

  ProjectDetailLogicProvider call(int projectId) =>
      ProjectDetailLogicProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectDetailLogicProvider';
}

/// Coordinación y estado del detalle. Logic propia de la página (co-locada).
/// Es un family: depende del `projectId` que recibe en `build`.

abstract class _$ProjectDetailLogic extends $Notifier<ProjectDetailLogicState> {
  late final _$args = ref.$arg as int;
  int get projectId => _$args;

  ProjectDetailLogicState build(int projectId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<ProjectDetailLogicState, ProjectDetailLogicState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ProjectDetailLogicState, ProjectDetailLogicState>,
              ProjectDetailLogicState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
