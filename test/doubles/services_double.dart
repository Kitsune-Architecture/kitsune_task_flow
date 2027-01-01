import 'dart:async';

import 'package:kitsune_task_flow/core/core.dart';

/// **Doubles of the services** (§8.3): they implement the contract, live in the
/// tests zone and are injected where the injection would put the real
/// implementation. They keep the data in memory, so they test the interface
/// without touching the database.
///
/// So that the interface sees the same failures as with the real ones, **they
/// consult the same policies** and answer with the same keys.
class ProjectsServiceDouble implements ProjectsServiceRule {
  /// Constructor, with the projects it starts with.
  ProjectsServiceDouble([List<ProjectsDataRule> projects = const []])
    : _projects = [...projects];

  final List<ProjectsDataRule> _projects;

  @override
  Future<ResponseRule<List<ProjectsDataRule>>> fetchAll() async =>
      SuccessResponseRule(data: List.unmodifiable(_projects));

  @override
  Future<ResponseRule<ProjectsDataRule>> fetchById(int id) async {
    for (final project in _projects) {
      if (project.id == id) {
        return SuccessResponseRule(data: project);
      }
    }
    return const FailureResponseRule(
      failure: NotFoundFailuresResponseRule.keyed(KeyProjectsDataRule.notFound),
    );
  }

  @override
  Future<ResponseRule<ProjectsDataRule>> create(String name) async {
    final normalized = ProjectsPolicyRule.normalizedName(name);
    if (ProjectsPolicyRule.nameProblem(normalized) case final problem?) {
      return FailureResponseRule(
        failure: ValidationFailuresResponseRule.keyed(problem),
      );
    }
    if (_projects.any((project) => project.name == normalized)) {
      return const FailureResponseRule(
        failure: ConflictFailuresResponseRule.keyed(
          KeyProjectsDataRule.nameTaken,
        ),
      );
    }
    final project = ProjectsDataRule.fromParts(
      id: _projects.length + 1,
      name: normalized,
      createdAt: DateTime(2026, 12, 8, 10),
    );
    _projects.insert(0, project);
    return SuccessResponseRule(data: project);
  }

  @override
  Future<ResponseRule<Unit>> delete(
    int id,
    GuardedBackupsDataRule backup,
  ) async {
    final before = _projects.length;
    _projects.removeWhere((project) => project.id == id);
    return _projects.length == before
        ? const FailureResponseRule(
            failure: NotFoundFailuresResponseRule.keyed(
              KeyProjectsDataRule.notFound,
            ),
          )
        : const SuccessResponseRule(data: unit);
  }
}

/// Double of the service of the backups: it keeps nothing, and fails if asked
/// to.
class BackupsServiceDouble implements BackupsServiceRule {
  /// Constructor.
  BackupsServiceDouble({this.fails = false});

  /// Whether none can be kept.
  final bool fails;

  @override
  Future<ResponseRule<GuardedBackupsDataRule>> guard(int projectId) async =>
      fails
      ? const FailureResponseRule(failure: InfrastructureFailuresResponseRule())
      : SuccessResponseRule(
          data: GuardedBackupsDataRule.fromParts(projectId: projectId),
        );

  @override
  Future<ResponseRule<int>> prune() async => const SuccessResponseRule(data: 0);
}

/// Double of the service of tasks, with its continuous operation.
class TasksServiceDouble implements TasksServiceRule {
  /// Constructor, with the tasks it starts with.
  TasksServiceDouble([List<TasksDataRule> tasks = const []])
    : _tasks = [...tasks];

  final List<TasksDataRule> _tasks;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  List<TasksDataRule> _of(int projectId) =>
      List.unmodifiable(_tasks.where((task) => task.projectId == projectId));

  @override
  Future<ResponseRule<List<TasksDataRule>>> fetchByProject(
    int projectId,
  ) async => SuccessResponseRule(data: _of(projectId));

  @override
  Stream<ResponseRule<List<TasksDataRule>>> watchByProject(
    int projectId,
  ) async* {
    yield SuccessResponseRule(data: _of(projectId));
    await for (final _ in _changes.stream) {
      yield SuccessResponseRule(data: _of(projectId));
    }
  }

  @override
  Future<ResponseRule<TasksDataRule>> create(
    int projectId,
    String title,
  ) async {
    final normalized = TasksPolicyRule.normalizedTitle(title);
    if (TasksPolicyRule.titleProblem(normalized) case final problem?) {
      return FailureResponseRule(
        failure: ValidationFailuresResponseRule.keyed(problem),
      );
    }
    final task = TasksDataRule.fromParts(
      id: _tasks.length + 1,
      projectId: projectId,
      title: normalized,
      done: false,
      createdAt: DateTime(2026, 12, 8, 10),
    );
    _tasks.add(task);
    _changes.add(null);
    return SuccessResponseRule(data: task);
  }

  @override
  Future<ResponseRule<Unit>> setDone(int id, {required bool done}) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index < 0) {
      return const FailureResponseRule(
        failure: NotFoundFailuresResponseRule.keyed(KeyTasksDataRule.notFound),
      );
    }
    _tasks[index] = _tasks[index].copyWith(done: done);
    _changes.add(null);
    return const SuccessResponseRule(data: unit);
  }

  @override
  Future<ResponseRule<int>> finishAll(int projectId) async {
    var count = 0;
    for (final (index, task) in _tasks.indexed) {
      if (task.projectId == projectId && !task.done) {
        _tasks[index] = task.copyWith(done: true);
        count++;
      }
    }
    _changes.add(null);
    return SuccessResponseRule(data: count);
  }

  @override
  Future<ResponseRule<Unit>> delete(int id) async {
    _tasks.removeWhere((task) => task.id == id);
    _changes.add(null);
    return const SuccessResponseRule(data: unit);
  }
}
