// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasks_logic_project_detail.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Las tareas de un proyecto, en tiempo real (§5.6).
///
/// Se suscribe a una **operación continua** (`watchByProject`): cada emisión es
/// un `ResponseRule<T>`, y la suscripción se cancela al descartar la lógica.
/// Las mutaciones no recargan a mano: la operación continua vuelve a emitir
/// ante cada cambio.

@ProviderFor(TasksLogicProjectDetail)
final tasksLogicProjectDetailProvider = TasksLogicProjectDetailFamily._();

/// Las tareas de un proyecto, en tiempo real (§5.6).
///
/// Se suscribe a una **operación continua** (`watchByProject`): cada emisión es
/// un `ResponseRule<T>`, y la suscripción se cancela al descartar la lógica.
/// Las mutaciones no recargan a mano: la operación continua vuelve a emitir
/// ante cada cambio.
final class TasksLogicProjectDetailProvider
    extends
        $NotifierProvider<TasksLogicProjectDetail, StateTasksProjectDetail> {
  /// Las tareas de un proyecto, en tiempo real (§5.6).
  ///
  /// Se suscribe a una **operación continua** (`watchByProject`): cada emisión es
  /// un `ResponseRule<T>`, y la suscripción se cancela al descartar la lógica.
  /// Las mutaciones no recargan a mano: la operación continua vuelve a emitir
  /// ante cada cambio.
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

/// Las tareas de un proyecto, en tiempo real (§5.6).
///
/// Se suscribe a una **operación continua** (`watchByProject`): cada emisión es
/// un `ResponseRule<T>`, y la suscripción se cancela al descartar la lógica.
/// Las mutaciones no recargan a mano: la operación continua vuelve a emitir
/// ante cada cambio.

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

  /// Las tareas de un proyecto, en tiempo real (§5.6).
  ///
  /// Se suscribe a una **operación continua** (`watchByProject`): cada emisión es
  /// un `ResponseRule<T>`, y la suscripción se cancela al descartar la lógica.
  /// Las mutaciones no recargan a mano: la operación continua vuelve a emitir
  /// ante cada cambio.

  TasksLogicProjectDetailProvider call(int projectId) =>
      TasksLogicProjectDetailProvider._(argument: projectId, from: this);

  @override
  String toString() => r'tasksLogicProjectDetailProvider';
}

/// Las tareas de un proyecto, en tiempo real (§5.6).
///
/// Se suscribe a una **operación continua** (`watchByProject`): cada emisión es
/// un `ResponseRule<T>`, y la suscripción se cancela al descartar la lógica.
/// Las mutaciones no recargan a mano: la operación continua vuelve a emitir
/// ante cada cambio.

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
