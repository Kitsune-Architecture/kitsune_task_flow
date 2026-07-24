// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'tasks_logic_shared.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Coordinación y estado de las tareas de un proyecto. Logic **global**
/// (shared/logic), family por `projectId`. Se suscribe a una **operación
/// continua** (`watchByProject`): cada emisión es un `ResponseRule<T>`, y la
/// suscripción se cancela en `onDispose`. Las mutaciones no refrescan a mano:
/// el `watch` re-emite ante cualquier cambio en la BD.

@ProviderFor(TasksLogicShared)
final tasksLogicSharedProvider = TasksLogicSharedFamily._();

/// Coordinación y estado de las tareas de un proyecto. Logic **global**
/// (shared/logic), family por `projectId`. Se suscribe a una **operación
/// continua** (`watchByProject`): cada emisión es un `ResponseRule<T>`, y la
/// suscripción se cancela en `onDispose`. Las mutaciones no refrescan a mano:
/// el `watch` re-emite ante cualquier cambio en la BD.
final class TasksLogicSharedProvider
    extends $NotifierProvider<TasksLogicShared, TasksLogicSharedState> {
  /// Coordinación y estado de las tareas de un proyecto. Logic **global**
  /// (shared/logic), family por `projectId`. Se suscribe a una **operación
  /// continua** (`watchByProject`): cada emisión es un `ResponseRule<T>`, y la
  /// suscripción se cancela en `onDispose`. Las mutaciones no refrescan a mano:
  /// el `watch` re-emite ante cualquier cambio en la BD.
  TasksLogicSharedProvider._({
    required TasksLogicSharedFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'tasksLogicSharedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$tasksLogicSharedHash();

  @override
  String toString() {
    return r'tasksLogicSharedProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  TasksLogicShared create() => TasksLogicShared();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TasksLogicSharedState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TasksLogicSharedState>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TasksLogicSharedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$tasksLogicSharedHash() => r'5013a00e70a67e4ea48cfa654be55d7394359e24';

/// Coordinación y estado de las tareas de un proyecto. Logic **global**
/// (shared/logic), family por `projectId`. Se suscribe a una **operación
/// continua** (`watchByProject`): cada emisión es un `ResponseRule<T>`, y la
/// suscripción se cancela en `onDispose`. Las mutaciones no refrescan a mano:
/// el `watch` re-emite ante cualquier cambio en la BD.

final class TasksLogicSharedFamily extends $Family
    with
        $ClassFamilyOverride<
          TasksLogicShared,
          TasksLogicSharedState,
          TasksLogicSharedState,
          TasksLogicSharedState,
          int
        > {
  TasksLogicSharedFamily._()
    : super(
        retry: null,
        name: r'tasksLogicSharedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Coordinación y estado de las tareas de un proyecto. Logic **global**
  /// (shared/logic), family por `projectId`. Se suscribe a una **operación
  /// continua** (`watchByProject`): cada emisión es un `ResponseRule<T>`, y la
  /// suscripción se cancela en `onDispose`. Las mutaciones no refrescan a mano:
  /// el `watch` re-emite ante cualquier cambio en la BD.

  TasksLogicSharedProvider call(int projectId) =>
      TasksLogicSharedProvider._(argument: projectId, from: this);

  @override
  String toString() => r'tasksLogicSharedProvider';
}

/// Coordinación y estado de las tareas de un proyecto. Logic **global**
/// (shared/logic), family por `projectId`. Se suscribe a una **operación
/// continua** (`watchByProject`): cada emisión es un `ResponseRule<T>`, y la
/// suscripción se cancela en `onDispose`. Las mutaciones no refrescan a mano:
/// el `watch` re-emite ante cualquier cambio en la BD.

abstract class _$TasksLogicShared extends $Notifier<TasksLogicSharedState> {
  late final _$args = ref.$arg as int;
  int get projectId => _$args;

  TasksLogicSharedState build(int projectId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<TasksLogicSharedState, TasksLogicSharedState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<TasksLogicSharedState, TasksLogicSharedState>,
              TasksLogicSharedState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
