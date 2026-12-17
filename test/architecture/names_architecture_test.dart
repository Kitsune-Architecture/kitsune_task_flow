import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'scan_architecture.dart';

/// **Los nombres** (§6.3) **y las partes de un service** (§5.2).
void main() {
  final files = ScanArchitecture.files();

  test('§6.3 · una clase auxiliar no lleva el sufijo de un elemento', () {
    // El sufijo afirma que la clase ES ese elemento, y una auxiliar no lo es.
    final suffix = RegExp(
      r'(?:ServiceUse|ServiceRule|DataRule|PolicyRule|ConsumerRule|AdapterUse|OriginUse|ResponseRule|Infra)$',
    );
    final found = <String>{
      for (final file in files)
        for (final name in file.declaredTypes)
          if (name.startsWith('_') && suffix.hasMatch(name))
            '§6.3 · ${file.path} · $name',
    };

    expectRuleArchitecture('§6.3', found);
  });

  test('§6.3 · un elemento de core/ solo se declara en core/', () {
    expectNoFaultsArchitecture('Núcleo', coreOutside(files));
  });

  test('§6.3 · un elemento de core/ fuera de core/: la regla lo ve', () {
    FileArchitecture file(String path, String source) =>
        FileArchitecture(path: path, source: source);

    expect(
      coreOutside([
        // La interfaz no inventa un dato que el núcleo no tiene.
        file(
          'lib/interface/pages/users/logic/users_logic_users.dart',
          'class AdminDataRule {}\nclass UsersLogicUsers {}',
        ),
        file(
          'lib/core/rules/data/users/users_data_rule.dart',
          'class UsersDataRule {}',
        ),
      ]),
      {
        'Núcleo · lib/interface/pages/users/logic/users_logic_users.dart · AdminDataRule',
      },
    );
  });

  test('§6.3 · un nombre con el sufijo de un elemento es el del archivo', () {
    expectRuleArchitecture('Elemento', elementArchitecture(files));
  });

  test('§6.3 · la regla ve lo que tiene que ver', () {
    FileArchitecture file(String path, String source) =>
        FileArchitecture(path: path, source: source);
    const data = 'lib/core/rules/data';
    const origins = 'lib/core/uses/origins';

    expect(
      elementArchitecture([
        // Otro elemento, y un miembro sin el sufijo.
        file(
          '$data/notes/notes_data_rule.dart',
          'class NotesDataRule {}\n'
              'enum StatusNotesDataRule { open, done }\n'
              'typedef StepNotes = ({String id});',
        ),
        file(
          '$origins/docs/docs_origin_use.dart',
          'class DocsOriginUse {}\nfinal class AssetsDocsOriginUse {}',
        ),
        // Las variantes de un tipo cerrado van juntas; su base es un elemento.
        file(
          '$data/docs/container/key_docs_data_rule.dart',
          'sealed class KeyDocsDataRule implements KeyFailuresResponseRule {}\n'
              'final class OrderKeyDocsDataRule extends KeyDocsDataRule {}',
        ),
        // El archivo de la respuesta es la única excepción.
        file(
          'lib/core/rules/responses/responses_rules.dart',
          'abstract class ResponseRule<T> {}\n'
              'final class SuccessResponseRule<T> extends ResponseRule<T> {}',
        ),
        // Un barril compuesto cierra en plural, y su clase, en singular.
        file(
          'lib/core/rules/responses/failures/failures_responses_rules.dart',
          'sealed class FailuresResponseRule {}',
        ),
      ]),
      {
        'Elemento · $data/notes/notes_data_rule.dart · StatusNotesDataRule',
        'Elemento · $origins/docs/docs_origin_use.dart · AssetsDocsOriginUse',
      },
    );
  });

  test('§5.2 · una parte de un service no sale de él', () {
    expectRuleArchitecture('Parte de un service', partArchitecture(files));
  });

  test('§5.2 · la regla ve lo que tiene que ver', () {
    FileArchitecture file(String path, String source) =>
        FileArchitecture(path: path, source: source);
    const service = 'lib/core/uses/services/projects';
    const trash = '$service/container/trash_part_projects_service_use.dart';
    final part = file(trash, 'class TrashPartProjectsServiceUse {}');
    final owner = file(
      '$service/container/projects_service_use.dart',
      'class ProjectsServiceUse implements ProjectsServiceRule {\n'
          '  final _trash = TrashPartProjectsServiceUse();\n}',
    );

    expect(part.isServicePart, isTrue);
    expect(owner.isServicePart, isFalse);
    // La usa su service, y nadie más.
    expect(partArchitecture([part, owner]), isEmpty);
    expect(
      partArchitecture([
        part,
        owner,
        file(
          '$service/projects_services_uses.dart',
          "export 'container/trash_part_projects_service_use.dart';",
        ),
        file(
          'lib/interface/shared/injections/projects/projects_injection_shared.dart',
          'final trash = TrashPartProjectsServiceUse();',
        ),
      ]),
      {
        'Parte de un service · $service/projects_services_uses.dart · $trash',
        'Parte de un service · lib/interface/shared/injections/projects/projects_injection_shared.dart · TrashPartProjectsServiceUse',
      },
    );
    // Fuera de un container/, o con un contrato, es otra cosa.
    expect(
      partArchitecture([
        file(
          '$service/trash_part_projects_service_use.dart',
          'class TrashPartProjectsServiceUse implements TrashServiceRule {}',
        ),
      ]),
      {
        'Parte de un service · $service/trash_part_projects_service_use.dart · fuera de un container/',
        'Parte de un service · $service/trash_part_projects_service_use.dart · TrashServiceRule',
      },
    );
  });
}

/// **Un tipo público con el sufijo de un elemento es el principal de su
/// archivo** (§6.3), en `core/` y en `configs/`: `StatusTasksDataRule` va en
/// `status_tasks_data_rule.dart`. Lo que no lo lleva es un miembro del
/// elemento de su archivo.
///
/// Quedan fuera el archivo de la respuesta y las variantes de una clase
/// `sealed` del mismo archivo. En `interface/` lo mide `principal`, por los
/// tipos de sus piezas.
Set<String> elementArchitecture(List<FileArchitecture> files) {
  final suffixes = {
    for (final file in files)
      if (_closingOf(file.path) case (final structure, final closing))
        for (final form in {structure, _singular(structure)})
          '${_pascal(form)}${_pascal(_singular(closing))}',
  };
  final found = <String>{};

  for (final file in files) {
    final position = _closingOf(file.path);
    if (position == null ||
        file.path == 'lib/core/rules/responses/responses_rules.dart') {
      continue;
    }
    final (structure, closing) = position;
    final base = file.path.split('/').last.replaceFirst('.dart', '');
    // El archivo de un barril compuesto cierra en plural; su clase, no.
    final main = {
      _pascal(base),
      _pascal(
        base.replaceFirst(
          RegExp('${RegExp.escape(structure)}_${RegExp.escape(closing)}s?\$'),
          '${_singular(structure)}_${_singular(closing)}',
        ),
      ),
    };
    final closed = {
      for (final match in RegExp(
        r'^sealed\s+class\s+(\w+)',
        multiLine: true,
      ).allMatches(file.code))
        match.group(1)!,
    };
    for (final match in RegExp(
      r'^(?:(?:abstract|final|sealed|base|interface|mixin)\s+)*'
      r'(?:class|mixin|enum|typedef|extension\s+type)\s+(?:const\s+)?'
      r'([A-Z]\w*)([^{;]*)',
      multiLine: true,
    ).allMatches(file.code)) {
      final name = match.group(1)!;
      final parents = RegExp(
        r'\b[A-Z]\w*\b',
      ).allMatches(match.group(2)!).map((parent) => parent.group(0));
      if (!main.contains(name) &&
          suffixes.any(name.endsWith) &&
          !parents.any(closed.contains)) {
        found.add('Elemento · ${file.path} · $name');
      }
    }
  }

  return found;
}

/// **Una parte de un service solo la conocen su service y sus demás partes**
/// (§5.2): vive en un `container/`, no implementa un contrato, y nada de fuera
/// de ese `container/` la nombra ni la exporta.
Set<String> partArchitecture(List<FileArchitecture> files) {
  final found = <String>{};

  for (final part in files.where((file) => file.isServicePart)) {
    if (!part.folder.endsWith('/container')) {
      found.add('Parte de un service · ${part.path} · fuera de un container/');
    }
    for (final match in RegExp(
      r'\bimplements\b[^{]*?\b(\w+ServiceRule)\b',
    ).allMatches(part.code)) {
      found.add('Parte de un service · ${part.path} · ${match.group(1)}');
    }
    for (final file in files) {
      if (file.folder == part.folder) {
        continue;
      }
      if (file.ownReferences.contains(part.path)) {
        found.add('Parte de un service · ${file.path} · ${part.path}');
      }
      for (final name in part.declaredTypes) {
        if (!name.startsWith('_') &&
            RegExp('\\b$name\\b').hasMatch(file.codeWithoutText)) {
          found.add('Parte de un service · ${file.path} · $name');
        }
      }
    }
  }

  return found;
}

/// La estructura y la sub-capa (o la capa, en `configs/`) que cierran el
/// nombre de un archivo de [path], o `null` si no es de `core/` ni de
/// `configs/`.
(String, String)? _closingOf(String path) => switch (path.split('/')) {
  ['lib', 'core', final sub, final structure, ..., _] => (structure, sub),
  ['lib', 'configs', final structure, ..., _] => (structure, 'configs'),
  _ => null,
};

String _singular(String folder) => folder.endsWith('ies')
    ? '${folder.substring(0, folder.length - 3)}y'
    : folder.endsWith('s')
    ? folder.substring(0, folder.length - 1)
    : folder;

String _pascal(String snake) => snake
    .split('_')
    .map((part) => part[0].toUpperCase() + part.substring(1))
    .join();

/// **Un elemento de `core/` solo se declara en `core/`** (§6.3 de la Base; caso
/// F18 de Kitsune para pantallas): un tipo con su sufijo **es** ese elemento, así
/// que fuera de `core/` y de `configs/` ningún tipo lo lleva. La interfaz no
/// inventa un dato que el núcleo no tiene: si existe `UsersDataRule`, no se
/// declara un `AdminDataRule`.
Set<String> coreOutside(List<FileArchitecture> files) {
  final suffix = RegExp(
    r'(?:ServiceUse|ServiceRule|DataRule|PolicyRule|ConsumerRule|AdapterUse|OriginUse|ResponseRule|Infra)$',
  );
  return {
    for (final file in files)
      if (file.layer != 'core' && file.layer != 'configs')
        for (final name in file.declaredTypes)
          if (suffix.hasMatch(name)) 'Núcleo · ${file.path} · $name',
  };
}
