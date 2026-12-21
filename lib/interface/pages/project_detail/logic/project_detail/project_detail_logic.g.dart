// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'project_detail_logic.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// La lógica propia de la página: el proyecto que enseña. Es un *family*:
/// depende del `projectId` que recibe en `build`.

@ProviderFor(ProjectDetailLogic)
final projectDetailLogicProvider = ProjectDetailLogicFamily._();

/// La lógica propia de la página: el proyecto que enseña. Es un *family*:
/// depende del `projectId` que recibe en `build`.
final class ProjectDetailLogicProvider
    extends $NotifierProvider<ProjectDetailLogic, StateProjectDetail> {
  /// La lógica propia de la página: el proyecto que enseña. Es un *family*:
  /// depende del `projectId` que recibe en `build`.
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
  Override overrideWithValue(StateProjectDetail value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StateProjectDetail>(value),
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
    r'7ea3547d2cae64f1730f8b62e7e1dd10aa2f1b7f';

/// La lógica propia de la página: el proyecto que enseña. Es un *family*:
/// depende del `projectId` que recibe en `build`.

final class ProjectDetailLogicFamily extends $Family
    with
        $ClassFamilyOverride<
          ProjectDetailLogic,
          StateProjectDetail,
          StateProjectDetail,
          StateProjectDetail,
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

  /// La lógica propia de la página: el proyecto que enseña. Es un *family*:
  /// depende del `projectId` que recibe en `build`.

  ProjectDetailLogicProvider call(int projectId) =>
      ProjectDetailLogicProvider._(argument: projectId, from: this);

  @override
  String toString() => r'projectDetailLogicProvider';
}

/// La lógica propia de la página: el proyecto que enseña. Es un *family*:
/// depende del `projectId` que recibe en `build`.

abstract class _$ProjectDetailLogic extends $Notifier<StateProjectDetail> {
  late final _$args = ref.$arg as int;
  int get projectId => _$args;

  StateProjectDetail build(int projectId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<StateProjectDetail, StateProjectDetail>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StateProjectDetail, StateProjectDetail>,
              StateProjectDetail,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
