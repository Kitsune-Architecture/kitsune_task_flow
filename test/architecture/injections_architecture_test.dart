import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'scan_architecture.dart';

/// **Who reads an injection** (case F11 of Kitsune for screens): one of the
/// tests the form recommends. What each layer imports is checked by the tool of
/// the Base (`kitsune_architecture_test.dart`).
void main() {
  final files = ScanArchitecture.files();

  test('Injections · only a logic reads an injection', () {
    expectRuleArchitecture('Injections', injectionsOutside(files));
  });

  test('Injections · the rule sees what it has to see', () {
    FileArchitecture file(String path, String source) =>
        FileArchitecture(path: path, source: source);
    const injection = 'lib/interface/shared/injections/tasks';

    expect(
      injectionsOutside([
        file(
          '$injection/tasks_injection_shared.dart',
          'final tasksInjectionProvider = Provider((ref) => 1);',
        ),
        // A logic, however long it lives, reads it.
        file(
          'lib/interface/pages/detail/logic/tasks/tasks_logic_detail.dart',
          'final x = ref.read(tasksInjectionProvider);',
        ),
        // The state of a widget is not a logic, even if it is "local".
        file(
          'lib/interface/pages/detail/views/tasks/tasks_view_detail.dart',
          'class _TasksViewDetailState extends ConsumerState<TasksViewDetail> {\n'
              '  late final x = ref.read(tasksInjectionProvider);\n'
              '}',
        ),
      ]),
      {
        'Injections · lib/interface/pages/detail/views/tasks/tasks_view_detail.dart · tasksInjectionProvider',
      },
    );
  });
}

/// **Only a logic reads an injection** (case F11 of Kitsune for screens): an
/// element of `logic/`, however long it lives (global, of a screen or local to
/// a widget, with `autoDispose` or `family`). A view, a page, a layout, a
/// component or a helper do not read it, **nor does the state of a widget or
/// its hooks**: what they need from the core they read from a logic. This way
/// there is a single door to `core/` in the interface.
Set<String> injectionsOutside(List<FileArchitecture> files) {
  const injections = 'lib/interface/shared/injections/';

  final declared = {
    for (final file in files)
      if (file.path.startsWith(injections))
        for (final match in RegExp(
          r'^final\s+(\w+)\s*=\s*Provider\b',
          multiLine: true,
        ).allMatches(file.code))
          match.group(1)!,
  };

  return {
    for (final file in files)
      if (file.layer == 'interface' &&
          !file.path.startsWith(injections) &&
          !file.path.contains('/logic/'))
        for (final name in declared)
          if (RegExp('\\b$name\\b').hasMatch(file.code))
            'Injections · ${file.path} · $name',
  };
}
