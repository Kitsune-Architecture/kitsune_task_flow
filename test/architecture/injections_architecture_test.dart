import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'scan_architecture.dart';

/// **Quién lee un injection** (caso F11 de Kitsune para pantallas): una prueba
/// de las que recomienda la forma. Lo que importa cada capa lo comprueba la
/// herramienta de la Base (`kitsune_architecture_test.dart`).
void main() {
  final files = ScanArchitecture.files();

  test('Injections · solo una lógica lee un injection', () {
    expectRuleArchitecture('Injections', injectionsOutside(files));
  });

  test('Injections · la regla ve lo que tiene que ver', () {
    FileArchitecture file(String path, String source) =>
        FileArchitecture(path: path, source: source);
    const injection = 'lib/interface/shared/injections/tasks';

    expect(
      injectionsOutside([
        file(
          '$injection/tasks_injection_shared.dart',
          'final tasksInjectionProvider = Provider((ref) => 1);',
        ),
        // Una lógica, viva lo que viva, lo lee.
        file(
          'lib/interface/pages/detail/logic/tasks/tasks_logic_detail.dart',
          'final x = ref.read(tasksInjectionProvider);',
        ),
        // El estado de un widget no es una lógica, aunque sea «local».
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

/// **Solo una lógica lee un injection** (caso F11 de Kitsune para pantallas):
/// un elemento de `logic/`, viva lo que viva —global, de una pantalla o local a
/// un widget, con `autoDispose` o `family`—. Una vista, una página, un layout,
/// un componente o un ayudante no lo leen, **tampoco el estado de un widget ni
/// sus hooks**: lo que necesitan del núcleo lo leen de una lógica. Así hay una
/// sola puerta a `core/` en la interfaz.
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
