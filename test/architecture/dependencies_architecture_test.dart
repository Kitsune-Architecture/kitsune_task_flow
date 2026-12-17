import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'packages_architecture.dart';
import 'pairs_architecture.dart';
import 'scan_architecture.dart';

/// **Quién puede importar a quién** (§7.3, §7.4 y R42–R43): las reglas que se
/// leen en el texto, porque una importación está o no está. Lo que necesita
/// juicio, como si un data rule decide, no se mide aquí.
void main() {
  final files = ScanArchitecture.files();

  test('R12 · core/ no conoce a interface/', () {
    final found = <String>{
      for (final file in files)
        if (file.layer == 'core')
          for (final target in file.ownReferences)
            if (target.startsWith('lib/interface/'))
              'R12 · ${file.path} · $target',
    };

    expectRuleArchitecture('R12', found);
  });

  test('R13 · interface/ no toca infra/, ni adapters, ni origins', () {
    final found = <String>{};

    for (final file in files.where((file) => file.layer == 'interface')) {
      for (final target in file.ownReferences) {
        if (target.startsWith('lib/core/infra/')) {
          found.add('R13 · ${file.path} · $target');
        }
      }
      // Se busca el uso y no la importación: `core.dart` re-exporta `uses/`
      // entero, y un adapter llegaría sin importarlo por su nombre.
      for (final match in RegExp(
        r'\b(\w+(?:AdapterUse|OriginUse))\b',
      ).allMatches(file.code)) {
        found.add('R13 · ${file.path} · ${match.group(1)}');
      }
    }

    expectRuleArchitecture('R13', found);
  });

  test('R14 y R34 · solo los injections crean un service use', () {
    final found = <String>{};
    // Una parte de un service la crea su service (§5.2): viven juntos.
    final parts = {
      for (final file in files)
        if (file.isServicePart)
          for (final name in file.declaredClasses) name: file.folder,
    };

    for (final file in files) {
      if (file.path.startsWith('lib/interface/shared/injections/')) {
        continue;
      }
      for (final match in RegExp(
        r'\b([A-Z]\w*ServiceUse)\s*\(',
      ).allMatches(file.code)) {
        final name = match.group(1)!;
        // Declarar no es crear: el constructor vive en su propio archivo.
        if (!file.declaredClasses.contains(name) &&
            parts[name] != file.folder) {
          found.add('R14 · ${file.path} · $name');
        }
      }
    }

    expectRuleArchitecture('R14', found);
  });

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

  test('R16 · infra/ no conoce a ningún otro elemento de core/', () {
    final found = <String>{
      for (final file in files)
        if (file.path.startsWith('lib/core/infra/'))
          for (final target in file.ownReferences)
            if (target.startsWith('lib/core/rules/') ||
                target.startsWith('lib/core/uses/'))
              'R16 · ${file.path} · $target',
    };

    expectRuleArchitecture('R16', found);
  });

  test('R31 · rules/ solo importa paquetes puros y no convierte JSON', () {
    // `dart:convert` es puro para el texto (`utf8`, `base64`), pero el JSON
    // es la forma en que una fuente guarda su dato: convertirlo es del
    // adapter (R24). Un paquete sin declarar lo dice §4.5.
    final json = RegExp(
      r'\b(jsonDecode|jsonEncode|JsonDecoder|JsonEncoder|JsonCodec|'
      r'json\.(decode|encode|decoder|encoder))\b',
    );
    final found = <String>{};

    for (final file in files) {
      if (!file.path.startsWith('lib/core/rules/')) {
        continue;
      }
      for (final (_, uri) in file.importLines) {
        final layer = layerOfArchitecture(uri);
        if (layer != null && layer != LayerPackageArchitecture.pure) {
          found.add('R31 · ${file.path} · $uri (${layer.name})');
        }
      }
      for (final match in json.allMatches(file.codeWithoutText)) {
        final line = ScanArchitecture.lineAt(file.codeWithoutText, match.start);
        found.add('R31 · ${file.path} · $line · ${match[0]} (JSON)');
      }
    }

    expectRuleArchitecture('R31', found);
  });

  test('R38 · un data rule no importa el de otro dominio', () {
    const data = 'lib/core/rules/data/';
    final rules = ScanArchitecture.rulesByDomain(files);
    final found = <String>{};

    for (final file in files.where((file) => file.path.startsWith(data))) {
      final own = file.path.substring(data.length).split('/').first;

      // Lo que importa, no lo que re-exporta: el barril de la Estructura
      // expone todos los dominios, y ese es su trabajo.
      for (final target in file.ownImports) {
        if (!target.startsWith(data)) {
          continue;
        }
        final other = target.substring(data.length).split('/').first;
        if (other != own && !kernelArchitecture.contains(other)) {
          found.add('R38 · ${file.path} · $other');
        }
      }

      // Y lo que usa, no solo lo que importa: por un barril de más arriba,
      // como `rules_core.dart`, se alcanzan los de todos los dominios. Se
      // pregunta por cualquier nombre: un miembro, como un enum, no lleva el
      // sufijo del elemento (§6.3).
      for (final match in RegExp(
        r'\b([A-Z]\w*)\b',
      ).allMatches(file.codeWithoutText)) {
        final other = rules[match.group(1)!];
        if (other != null &&
            other != own &&
            !kernelArchitecture.contains(other)) {
          found.add('R38 · ${file.path} · ${match.group(1)}');
        }
      }
    }

    expectRuleArchitecture('R38', found);
  });

  test('R42 · solo un service use invoca una policy rule', () {
    const policies = 'lib/core/rules/policies/';
    final found = <String>{};

    for (final file in files) {
      if (file.path.startsWith('lib/core/uses/services/') ||
          file.path.startsWith(policies)) {
        continue;
      }
      // Se busca el uso y no la importación: `core.dart` re-exporta `rules/`
      // entero, y la interfaz alcanzaría una policy sin nombrar su archivo.
      final used = {
        for (final match in RegExp(
          r'\b([A-Z]\w*PolicyRule)\b',
        ).allMatches(file.code))
          match.group(1)!,
      };
      for (final name in used) {
        found.add('R42 · ${file.path} · $name');
      }
      if (used.isEmpty &&
          file.ownImports.any((target) => target.startsWith(policies))) {
        found.add('R42 · ${file.path} · importa policies/ sin usarlas');
      }
    }

    expectRuleArchitecture('R42', found);
  });

  test('R43 · una policy solo conoce su dominio y el kernel', () {
    const policies = 'lib/core/rules/policies/';
    const data = 'lib/core/rules/data/';
    final rules = ScanArchitecture.rulesByDomain(files);
    final found = <String>{};

    for (final file in files.where((file) => file.path.startsWith(policies))) {
      final own = file.path.substring(policies.length).split('/').first;

      for (final target in file.ownReferences) {
        if (target.startsWith('lib/core/uses/') ||
            target.startsWith('lib/core/infra/') ||
            target.startsWith('lib/interface/')) {
          found.add('R43 · ${file.path} · $target');
          continue;
        }
        // El barril de la Estructura (data_rules.dart) es su puerta: lo que
        // usa de él lo vigila el bucle de abajo.
        if (target.startsWith(data) &&
            target.substring(data.length).contains('/')) {
          final other = target.substring(data.length).split('/').first;
          if (other != own && !kernelArchitecture.contains(other)) {
            found.add('R43 · ${file.path} · $target');
          }
        }
      }

      // Y lo que usa, no solo lo que importa: por el barril de la Estructura
      // se alcanzan los de todos los dominios, también sus miembros, que no
      // llevan el sufijo del elemento (§6.3).
      for (final match in RegExp(
        r'\b([A-Z]\w*)\b',
      ).allMatches(file.codeWithoutText)) {
        final other = rules[match.group(1)!];
        if (other != null &&
            other != own &&
            !kernelArchitecture.contains(other)) {
          found.add('R43 · ${file.path} · ${match.group(1)}');
        }
      }
    }

    expectRuleArchitecture('R43', found);
  });

  test('§8.4 · un dominio del kernel solo conoce el kernel', () {
    const rules = 'lib/core/rules/';
    final domains = ScanArchitecture.rulesByDomain(files);
    final found = <String>{};
    final seen = <String>{};

    String? domainOf(String path) {
      for (final part in const ['data/', 'policies/']) {
        // El barril de la Estructura no es un dominio: es la puerta de todos.
        if (path.startsWith('$rules$part') &&
            path.substring('$rules$part'.length).contains('/')) {
          return path.substring('$rules$part'.length).split('/').first;
        }
      }
      return null;
    }

    for (final file in files) {
      final own = domainOf(file.path);
      if (own == null || !kernelArchitecture.contains(own)) {
        continue;
      }
      seen.add(own);
      for (final target in file.ownReferences) {
        final other = domainOf(target);
        if (target.startsWith('lib/core/uses/') ||
            target.startsWith('lib/core/infra/') ||
            target.startsWith('lib/interface/') ||
            (other != null && !kernelArchitecture.contains(other))) {
          found.add('§8.4 · ${file.path} · $target');
        }
      }
      // Y lo que usa, lleve o no el sufijo del elemento: por esa puerta se
      // alcanzan los de todos los dominios.
      for (final match in RegExp(
        r'\b([A-Z]\w*)\b',
      ).allMatches(file.codeWithoutText)) {
        final other = domains[match.group(1)!];
        if (other != null && !kernelArchitecture.contains(other)) {
          found.add('§8.4 · ${file.path} · ${match.group(1)}');
        }
      }
    }

    expectNoneArchitecture(
      kernelArchitecture.difference(seen).toList()..sort(),
      'Dominios declarados como kernel que no existen en rules/.',
    );
    expectNoFaultsArchitecture('§8.4', found);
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
