import 'package:flutter_test/flutter_test.dart';

import 'exceptions_architecture.dart';
import 'scan_architecture.dart';

/// **Los contenedores, sus barriles y el nombre por la posición** (R7, R8, R10
/// y R39).
void main() {
  final files = ScanArchitecture.files();
  final directories = ScanArchitecture.directories();

  test('R7 · container/ es el último nivel y agrupa dos o más archivos', () {
    final found = <String>{
      for (final directory in directories)
        if (directory.isGeneric) ...{
          if (directory.ownFiles.length < 2)
            'R7 · ${directory.path} · ${directory.ownFiles.length} archivo',
          if (directory.ownDirectories.isNotEmpty)
            'R7 · ${directory.path} · tiene carpetas dentro',
        },
    };

    expectRuleArchitecture('R7', found);
  });

  test('R10 · varios archivos reales juntos viven en un container/', () {
    final found = <String>{
      for (final directory in directories)
        if (!directory.isGeneric && directory.ownFiles.length > 1)
          'R10 · ${directory.path} · ${directory.ownFiles.join(', ')}',
    };

    expectRuleArchitecture('R10', found);
  });

  test('R8 · todo contenedor tiene su puerta', () {
    final found = <String>{
      for (final directory in directories)
        if (!directory.isGeneric &&
            directory.ownFiles.isEmpty &&
            directory.ownDirectories.isNotEmpty)
          'R8 · ${directory.path} · sin barril',
    };

    expectRuleArchitecture('R8', found);
  });

  test('R8 · lo de un container/ no se alcanza desde fuera de su Dominio', () {
    final found = <String>{};

    for (final file in files) {
      for (final target in file.ownReferences) {
        if (!target.contains('/container/')) {
          continue;
        }
        final owner = target.substring(0, target.indexOf('/container/'));
        if (!file.path.startsWith('$owner/')) {
          found.add('R8-ACCESO · ${file.path} · $target');
        }
      }

      for (final target in file.ownImports) {
        if (outsideSubDomainArchitecture(file.path, target) != null) {
          found.add('R8-ACCESO · ${file.path} · $target');
        }
      }
    }

    expectRuleArchitecture('R8-ACCESO', found);
  });

  test('R8 · cada import entra por el barril que le toca', () {
    // Se entra por el barril del contenedor más alto que contiene lo que se
    // importa y no contiene a quien importa: algo de core/ desde interface/,
    // por core.dart; algo de rules/ desde uses/, por rules_core.dart. Lo de un
    // container/ lo vigila la regla de arriba. Mide lib/, no test/: las
    // pruebas viven fuera y Kitsune no las controla (§8.2).
    final found = <String>{};

    for (final file in files) {
      for (final target in file.ownImports) {
        final expected = barrelForArchitecture(file.folder, target);
        if (expected != null && expected != target) {
          found.add('R8-BARRIL · ${file.path} · $target · por $expected');
        }
      }
    }

    expectNoFaultsArchitecture('R8-BARRIL', found);
  });

  test('R39 · el nombre de un archivo lleva su posición', () {
    // En core/, configs/ y app/. En las pantallas y en shared/ lo mide la
    // regla del dueño, que añade la cadena de la pantalla.
    expectRuleArchitecture('R39', positionArchitecture(files));
  });

  test('R39 · la regla ve lo que tiene que ver', () {
    Set<String> of(String path) =>
        positionArchitecture([FileArchitecture(path: path, source: '')]);

    // De dentro hacia fuera, con el nombre exacto de cada carpeta.
    expect(
      of('lib/core/uses/services/tasks/reader/reader_tasks_service_use.dart'),
      isEmpty,
    );
    expect(
      of('lib/core/uses/services/tasks/reader/tasks_reader_service_use.dart'),
      hasLength(1),
    );
    // La carpeta tables/ no es table.
    expect(
      of(
        'lib/core/infra/database/tables/container/tasks_table_database_infra.dart',
      ),
      hasLength(1),
    );
    // Un elemento cierra en singular, y un barril, en plural.
    expect(of('lib/core/rules/policies/trash/trash_policy_rule.dart'), isEmpty);
    expect(of('lib/core/rules/policies/policies_rules.dart'), isEmpty);
    expect(of('lib/core/infra/console/console_infras.dart'), isEmpty);
    expect(of('lib/configs/constants/app/app_constant_config.dart'), isEmpty);
    // En app/, la sub-capa también cierra el nombre.
    expect(of('lib/interface/app/router/home/home_router_app.dart'), isEmpty);
    expect(of('lib/interface/app/router/home/home_router.dart'), hasLength(1));
  });

  test('R8 · a un sub-Dominio de una vista se llega nivel a nivel', () {
    const views = 'lib/interface/pages/report/views';
    const table = '$views/canvas/table/table_sub_view_canvas_report.dart';
    const inside = '$views/canvas/table/container/rows_table_report.dart';

    // Desde su vista, por su barril: sí.
    expect(
      outsideSubDomainArchitecture(
        '$views/canvas/canvas_view_report.dart',
        table,
      ),
      isNull,
    );
    // Desde dentro de su sub-Dominio: sí.
    expect(
      outsideSubDomainArchitecture(
        '$views/canvas/table/x_table_report.dart',
        inside,
      ),
      isNull,
    );
    // Desde su vista, saltándose el barril del sub-Dominio: no.
    expect(
      outsideSubDomainArchitecture(
        '$views/canvas/canvas_view_report.dart',
        inside,
      ),
      '$views/canvas/table',
    );
    // Desde otra vista de la misma pantalla: no.
    expect(
      outsideSubDomainArchitecture(
        '$views/format/format_view_report.dart',
        table,
      ),
      '$views/canvas/table',
    );
    // Desde la página: no.
    expect(
      outsideSubDomainArchitecture(
        'lib/interface/pages/report/report_page.dart',
        table,
      ),
      '$views/canvas/table',
    );
  });
}

/// **El sub-Dominio de una vista que [importer] alcanza sin pasar por su
/// puerta**, o `null` si entra bien.
///
/// Un sub-Dominio de una vista solo se importa desde dentro de la carpeta que
/// lo contiene, y por su barril: el archivo que se llama como él. Nivel a
/// nivel, también para uno anidado.
String? outsideSubDomainArchitecture(String importer, String target) {
  final views = target.indexOf('/views/');
  if (views < 0) {
    return null;
  }

  final head = target.substring(0, views + '/views/'.length);
  final folders = target.substring(head.length).split('/')..removeLast();

  // El primer nivel es la vista: la vigila la regla de la pieza ajena.
  for (var depth = 1; depth < folders.length; depth++) {
    final name = folders[depth];
    if (name == 'container') {
      continue;
    }

    final parent = '$head${folders.take(depth).join('/')}';
    final domain = '$head${folders.take(depth + 1).join('/')}';

    if (importer.startsWith('$domain/')) {
      continue;
    }
    if (!importer.startsWith('$parent/')) {
      return domain;
    }

    final rest = target.substring(domain.length + 1);
    if (rest.contains('/') || !rest.startsWith('${name}_')) {
      return domain;
    }
  }

  return null;
}

/// **El barril por el que [importer] (una carpeta) tiene que entrar para
/// llegar a [target]**: el del contenedor más alto que contiene a [target] y
/// no contiene a [importer]. `null` si [target] está en la propia carpeta,
/// en una que la contiene o dentro de un `container/`.
String? barrelForArchitecture(String importer, String target) {
  final from = importer.isEmpty ? <String>[] : importer.split('/');
  final to = target.split('/')..removeLast();
  var shared = 0;
  while (shared < from.length &&
      shared < to.length &&
      from[shared] == to[shared]) {
    shared++;
  }
  if (shared == to.length || to[shared] == 'container') {
    return null;
  }
  // Una carpeta que no es container/ tiene un solo archivo propio (R10): su
  // barril.
  final door = DirectoryArchitecture(to.take(shared + 1).join('/'));
  return '${door.path}/${door.ownFiles.single}';
}

/// **R39: el nombre de un archivo es función pura de su posición** (§6.2):
/// de dentro hacia fuera, el nombre exacto de cada carpeta de dominio (sin
/// `container/`) hasta su estructura, y al final la estructura y la sub-capa,
/// en singular en un elemento y en plural en un barril. Delante puede ir el
/// nombre del elemento, si su dominio guarda varios.
///
/// Mide `core/`, `configs/` y `app/`; las pantallas y `shared/`, la regla
/// del dueño.
Set<String> positionArchitecture(List<FileArchitecture> files) => {
  for (final file in files)
    if (_positionOf(file.path) case final position?
        when !position.hasMatch(
          file.path.split('/').last.replaceFirst('.dart', ''),
        ))
      'R39 · ${file.path}',
};

/// Lo que tiene que decir el nombre del archivo de [path], o `null` si
/// R39 no lo mide aquí.
RegExp? _positionOf(String path) {
  final parts = path.split('/');
  final (structure, closing, domains) = switch (parts) {
    ['lib', 'core', final sub, final structure, ...final rest, _] => (
      structure,
      sub,
      rest,
    ),
    ['lib', 'configs', final structure, ...final rest, _] => (
      structure,
      'configs',
      rest,
    ),
    ['lib', 'interface', 'app', final structure, ...final rest, _] => (
      structure,
      'app',
      rest,
    ),
    _ => (null, null, const <String>[]),
  };
  if (structure == null || closing == null) {
    return null;
  }
  String either(String folder) {
    final one = folder.endsWith('ies')
        ? '${folder.substring(0, folder.length - 3)}y'
        : folder.endsWith('s')
        ? folder.substring(0, folder.length - 1)
        : folder;
    return '(?:${RegExp.escape(folder)}|${RegExp.escape(one)})';
  }

  final chain = [
    for (final folder in domains.reversed)
      if (folder != 'container') RegExp.escape(folder),
  ];
  final closingForms = '(?:${RegExp.escape(closing)}s?|${either(closing)})';
  return RegExp(
    '(?:^|_)${[...chain, either(structure), closingForms].join('_')}\$',
  );
}
