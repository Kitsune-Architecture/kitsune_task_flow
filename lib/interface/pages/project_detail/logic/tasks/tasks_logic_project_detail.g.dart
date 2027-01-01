// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasks_logic_project_detail.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The tasks of a project, in real time (§5.6).
///
/// It subscribes to a **continuous operation** (`watchByProject`): each
/// emission is a `ResponseRule<T>`, and the subscription is cancelled when the
/// logic is disposed. The mutations do not reload by hand: the continuous
/// operation emits again on every change.

@ProviderFor(TasksLogicProjectDetail)
final tasksLogicProjectDetailProvider = TasksLogicProjectDetailFamily._();

/// The tasks of a project, in real time (§5.6).
///
/// It subscribes to a **continuous operation** (`watchByProject`): each
/// emission is a `ResponseRule<T>`, and the subscription is cancelled when the
/// logic is disposed. The mutations do not reload by hand: the continuous
/// operation emits again on every change.
final class TasksLogicProjectDetailProvider
    extends
        $NotifierProvider<TasksLogicProjectDetail, StateTasksProjectDetail> {
  /// The tasks of a project, in real time (§5.6).
  ///
  /// It subscribes to a **continuous operation** (`watchByProject`): each
  /// emission is a `ResponseRule<T>`, and the subscription is cancelled when the
  /// logic is disposed. The mutations do not reload by hand: the continuous
  /// operation emits again on every change.
  TasksLogicProjectDetailProvider._({
    required TasksLogicProjectDetailFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'tasksLogicProjectDetailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tasksLogicProjectDetailHash();

  @override
  String toString() {
    return r'tasksLogicProjectDetailProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TasksLogicProjectDetail create() => TasksLogicProjectDetail();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(StateTasksProjectDetail value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<StateTasksProjectDetail>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TasksLogicProjectDetailProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tasksLogicProjectDetailHash() =>
    r'ce1482337c6386ffe8574acc12e7c48a8754c134';

/// The tasks of a project, in real time (§5.6).
///
/// It subscribes to a **continuous operation** (`watchByProject`): each
/// emission is a `ResponseRule<T>`, and the subscription is cancelled when the
/// logic is disposed. The mutations do not reload by hand: the continuous
/// operation emits again on every change.

final class TasksLogicProjectDetailFamily extends $Family
    with
        $ClassFamilyOverride<
          TasksLogicProjectDetail,
          StateTasksProjectDetail,
          StateTasksProjectDetail,
          StateTasksProjectDetail,
          int
        > {
  TasksLogicProjectDetailFamily._()
    : super(
        retry: null,
        name: r'tasksLogicProjectDetailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The tasks of a project, in real time (§5.6).
  ///
  /// It subscribes to a **continuous operation** (`watchByProject`): each
  /// emission is a `ResponseRule<T>`, and the subscription is cancelled when the
  /// logic is disposed. The mutations do not reload by hand: the continuous
  /// operation emits again on every change.

  TasksLogicProjectDetailProvider call(int projectId) =>
      TasksLogicProjectDetailProvider._(argument: projectId, from: this);

  @override
  String toString() => r'tasksLogicProjectDetailProvider';
}

/// The tasks of a project, in real time (§5.6).
///
/// It subscribes to a **continuous operation** (`watchByProject`): each
/// emission is a `ResponseRule<T>`, and the subscription is cancelled when the
/// logic is disposed. The mutations do not reload by hand: the continuous
/// operation emits again on every change.

abstract class _$TasksLogicProjectDetail
    extends $Notifier<StateTasksProjectDetail> {
  late final _$args = ref.$arg as int;
  int get projectId => _$args;

  StateTasksProjectDetail build(int projectId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<StateTasksProjectDetail, StateTasksProjectDetail>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<StateTasksProjectDetail, StateTasksProjectDetail>,
              StateTasksProjectDetail,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
