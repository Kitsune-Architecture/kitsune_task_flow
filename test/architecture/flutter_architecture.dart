import 'scan_architecture.dart';

/// **Las reglas de la interfaz de Flutter**, traducidas a lo que se lee en el
/// texto (Kitsune para Flutter, *Las pruebas de arquitectura de la interfaz*).
///
/// Cada una devuelve sus faltas como `'<regla> · <archivo>[:<línea>] · <qué>'`.
abstract final class FlutterArchitecture {
  /// **El dueño va en el nombre, al final**: el de cada archivo y cada nombre
  /// público de un layout, una página o `shared/` lleva la cadena de su ruta
  /// hasta la sub-capa, con la carpeta de su componente si la tiene. El dueño
  /// no se nombra a sí mismo, y en una clase de una familia de Flutter va
  /// antes de su sufijo (`SaveSummaryEditorIntent`).
  static Set<String> owner(List<FileArchitecture> files) {
    final found = <String>{};

    for (final file in files) {
      final owners = chainOf(file.path);
      if (owners == null || _isBarrel(file)) {
        continue;
      }

      final head = owners.first;
      final tail = owners.skip(1);
      final types = _types.join('|');
      final snakeTypes = _snakeTypes.join('|');

      // `<Concepto><Tipo><Dueño>`: el nombre acaba en la cadena de dueños…
      final suffix = RegExp(
        '${_pascal(head)}(?:$types)?${tail.map(_pascal).join()}\$',
      );
      // …o es el del propio dueño, que no se nombra a sí mismo.
      final own = RegExp(
        '^${_pascal(head)}(?:$types)${tail.map(_pascal).join()}\$',
      );

      final base = file.path.split('/').last.replaceFirst('.dart', '');
      final snakeSuffix = RegExp(
        '_$head(?:_(?:$snakeTypes))?${tail.map((owner) => '_$owner').join()}\$',
      );
      final ownFile = RegExp(
        '^${head}_(?:$snakeTypes)${tail.map((owner) => '_$owner').join()}\$',
      );
      if (!snakeSuffix.hasMatch(base) && !ownFile.hasMatch(base)) {
        found.add('Dueño · ${file.path}');
      }

      for (final name in publicNames(file)) {
        final bare = _withoutFamily(file, name);
        final pascal = bare[0].toUpperCase() + bare.substring(1);
        if (!suffix.hasMatch(pascal) && !own.hasMatch(pascal)) {
          found.add('Dueño · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **Una clase de una familia que Flutter nombra siempre igual acaba como
  /// ella** (§6.5): `_SaveSummaryIntent`, no `_IntentSaveSummary`.
  static Set<String> family(List<FileArchitecture> files) => {
    for (final file in files)
      if (file.layer == 'interface')
        for (final MapEntry(:key, :value) in _familyOf(file).entries)
          if (!key.endsWith(value)) 'Familia · ${file.path} · $key · $value',
  };

  /// **Una pieza de una pantalla solo la usa su pantalla**: nada de fuera de
  /// un layout o de una página importa lo que hay dentro, salvo su puerta (el
  /// archivo de la pantalla y, en un layout, sus páginas). **Tampoco lo
  /// exporta**: por el barril de encima, `pages.dart`, saldría a todos.
  static Set<String> foreign(List<FileArchitecture> files) => {
    for (final file in files)
      for (final target in file.ownReferences)
        if (_rootOf(target) case final root?
            when root != _rootOf(file.path) && !_opens(target, root))
          'Ajena · ${file.path} · $target',
  };

  /// **La puerta de una pantalla solo deja salir sus páginas**: un layout
  /// exporta sus páginas, porque el router tiene que nombrarlas, y una página
  /// no exporta nada suyo. Lo que exportara se alcanzaría por su barril desde
  /// cualquier sitio, y [foreign] no lo vería.
  static Set<String> door(List<FileArchitecture> files) {
    final found = <String>{};

    for (final file in files) {
      final root = _rootOf(file.path);
      if (root == null || !_opens(file.path, root)) {
        continue;
      }
      final page = RegExp(
        r'^pages/\w+/[^/]+$',
      ).hasMatch(file.path.substring(root.length));
      for (final target in file.ownExports) {
        if (page ||
            !target.startsWith('${root}pages/') ||
            !_opens(target, root)) {
          found.add('Puerta · ${file.path} · $target');
        }
      }
    }

    return found;
  }

  /// **Todo método o función privada de una vista o un diálogo que devuelve
  /// un widget lleva el nombre de su nivel** (`SubView`, `PartView`).
  static Set<String> level(List<FileArchitecture> files) => {
    for (final file in _views(files))
      for (final match in RegExp(
        r'^\s*(?:Widget\??|PreferredSizeWidget\??|(?:List|Iterable)<Widget\??>\??)'
        r'\s+(_\w+)\s*[(<]',
        multiLine: true,
      ).allMatches(file.code))
        if (!_leveled.hasMatch(match.group(1)!))
          'Nivel · ${file.path} · ${match.group(1)}',
  };

  /// **Toda clase privada de una vista que sea un widget dice su nivel**, por
  /// su superclase y no por si su nombre dice «View».
  static Set<String> piece(List<FileArchitecture> files) {
    final found = <String>{};

    for (final file in _views(files)) {
      final widgets = _widgetClasses(file);
      for (final name in file.declaredTypes) {
        if (name.startsWith('_') &&
            (widgets.contains(name) || name.contains('View')) &&
            !_leveled.hasMatch(name)) {
          found.add('Pieza · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **Ninguna parte lee la lógica**: si la necesita, es una sub-vista.
  static Set<String> part(List<FileArchitecture> files) => {
    for (final file in files)
      for (final match in RegExp(
        r'class\s+(_?\w*PartView\w*)\s+extends\s+(?:Hook)?Consumer',
      ).allMatches(file.code))
        'Parte · ${file.path} · ${match.group(1)}',
  };

  /// **Un componente es independiente**: no usa el núcleo, una lógica, un
  /// injection, un ayudante, un diálogo, una vista, los textos del proyecto,
  /// el paquete del estado ni uno que actúe fuera; y no es un `Consumer` ni
  /// recibe un `ref`. **Tampoco por otro**: no llama a un `of(context)` del
  /// proyecto, ni a una extensión de `BuildContext` que use algo de eso.
  ///
  /// **Se miran los nombres que usa, no el barril por el que entra**: un
  /// componente entra a `shared/` por `shared_interface.dart`, como todos
  /// (§3.3), y ese barril trae también lo que no puede usar.
  static Set<String> independent(List<FileArchitecture> files) {
    final found = <String>{};
    final foreign = {
      for (final file in files)
        if (file.layer == 'interface')
          if (_foreignToComponent(file.path) case final what?)
            for (final name in file.topLevelNames) name: what,
    };
    final readers = _contextReaders(files);
    final extensions = _dependentExtensions(files, foreign);

    for (final file in files.where(
      (file) => file.layer == 'interface' && file.path.contains('/components/'),
    )) {
      for (final (line, raw) in file.importLines) {
        if (_forbiddenImport(file, raw) case final what?) {
          found.add('Independiente · ${file.path}:$line · $what');
        }
      }
      final code = file.codeWithoutText;
      for (final match in _contextCall.allMatches(code)) {
        final call = match.group(1)!;
        // El de su propio componente es suyo.
        if (readers[call] case final path?
            when _componentOf(path) != _componentOf(file.path)) {
          found.add(
            'Independiente · ${file.path}:${ScanArchitecture.lineAt(code, match.start)} · $call',
          );
        }
      }
      for (final match in _memberCall.allMatches(code)) {
        final name = match.group(1)!;
        if (extensions[name] case final what?) {
          found.add(
            'Independiente · ${file.path}:${ScanArchitecture.lineAt(code, match.start)} · $what · $name',
          );
        }
      }
      for (final match in _word.allMatches(code)) {
        final name = match.group(0)!;
        if (foreign[name] case final what? when !_declares(code, name)) {
          found.add(
            'Independiente · ${file.path}:${ScanArchitecture.lineAt(code, match.start)} · $what · $name',
          );
        }
      }
      for (final (pattern, what) in _forbiddenCode) {
        for (final match in pattern.allMatches(file.code)) {
          found.add(
            'Independiente · ${file.path}:${ScanArchitecture.lineAt(file.code, match.start)} · $what',
          );
        }
      }
    }

    return found;
  }

  /// **Un ayudante es puro: conoce tipos, no lee estado** (ni un `WidgetRef`
  /// ni un provider).
  static Set<String> helper(List<FileArchitecture> files) => {
    for (final file in files)
      if (file.layer == 'interface' && file.path.contains('/helpers/'))
        for (final match in RegExp(
          r'\bWidgetRef\b|\b[a-z]\w*Provider\b',
        ).allMatches(file.code))
          'Ayudante · ${file.path}:${ScanArchitecture.lineAt(file.code, match.start)} · ${match.group(0)}',
  };

  /// **Una lógica no conoce las piezas**: no importa vistas, componentes ni
  /// diálogos, ni los nombra.
  static Set<String> logic(List<FileArchitecture> files) {
    final found = <String>{};
    final pieces = RegExp(r'/(?:views|components|dialogs)/');
    final names = {
      for (final file in files)
        if (file.layer == 'interface' && pieces.hasMatch(file.path))
          ...publicNames(file),
    };
    final named = RegExp('\\b(${names.map(RegExp.escape).join('|')})\\b');

    for (final file in files.where(
      (file) => file.layer == 'interface' && file.path.contains('/logic/'),
    )) {
      for (final (line, raw) in file.importLines) {
        final target = file.resolve(raw);
        if (target != null && pieces.hasMatch(target)) {
          found.add('Lógica · ${file.path}:$line · $target');
        }
      }
      if (names.isEmpty) {
        continue;
      }
      for (final match in named.allMatches(file.code)) {
        found.add(
          'Lógica · ${file.path}:${ScanArchitecture.lineAt(file.code, match.start)} · ${match.group(1)}',
        );
      }
    }

    return found;
  }

  /// **La cadena de dueños de un archivo**, del más cercano a la sub-capa:
  /// `[task_list, project_detail]` para una vista de `project_detail`,
  /// `[message, shared]` para lo de un componente compartido, o `null` si el
  /// archivo no es de una pantalla ni de `shared/`.
  static List<String>? chainOf(String path) {
    final owners = ownersOf(path);
    if (owners == null) {
      return null;
    }
    final folders = RegExp(
      r'/(?:views|components)/((?:[^/]+/)*)[^/]+\.dart$',
    ).firstMatch(path);
    if (folders == null) {
      return owners;
    }
    return [
      ...folders
          .group(1)!
          .split('/')
          .where((folder) => folder.isNotEmpty && folder != 'container')
          .toList()
          .reversed,
      ...owners,
    ];
  }

  /// **Los dueños de una pantalla**: la página y su layout, la pantalla sola,
  /// o `shared`.
  static List<String>? ownersOf(String path) {
    if (path.startsWith('lib/interface/shared/')) {
      return const ['shared'];
    }
    final page = RegExp(
      r'^lib/interface/layouts/(\w+)/pages/(\w+)/',
    ).firstMatch(path);
    if (page != null) {
      return [page.group(2)!, page.group(1)!];
    }
    final screen = RegExp(
      r'^lib/interface/(?:pages|layouts)/(\w+)/',
    ).firstMatch(path);
    return screen == null ? null : [screen.group(1)!];
  }

  /// **Los nombres públicos de un archivo**: sus tipos y las funciones que
  /// devuelven una pieza. Las demás hacen algo o calculan un valor, y se
  /// nombran como se dice en el idioma del código (§6.4).
  static Set<String> publicNames(FileArchitecture file) => {
    ...file.declaredTypes.where((name) => !name.startsWith('_')),
    for (final match in RegExp(
      r'^extension\s+(\w+)\s+on\b',
      multiLine: true,
    ).allMatches(file.code))
      match.group(1)!,
    for (final match in RegExp(
      r'^(?:Widget\??|PreferredSizeWidget\??|(?:List|Iterable)<Widget\??>\??)'
      r'\s+([a-z]\w*)\s*[(<]',
      multiLine: true,
    ).allMatches(file.code))
      match.group(1)!,
  };

  static const List<String> _types = [
    'Page',
    'Layout',
    'View',
    'SubView',
    'PartView',
    'Dialog',
    'Component',
    'Logic',
    'Helper',
    'Extension',
    'Injection',
  ];

  static const List<String> _snakeTypes = [
    'page',
    'layout',
    'view',
    'sub_view',
    'part_view',
    'dialog',
    'component',
    'logic',
    'helper',
    'extension',
    'injection',
  ];

  /// Las familias de Flutter que se respetan y cómo acaban las suyas (Kitsune
  /// para Flutter, *Los nombres que pone la tecnología*). Es una lista cerrada.
  static final Map<RegExp, String> _families = {
    RegExp(r'^Intent$'): 'Intent',
    RegExp(r'^(?:Context)?Action$'): 'Action',
    RegExp(r'^CustomPainter$'): 'Painter',
    RegExp(r'^CustomClipper$'): 'Clipper',
    RegExp(r'GestureRecognizer$'): 'Recognizer',
    RegExp(r'ScrollPhysics$'): 'Physics',
    RegExp(r'ScrollBehavior$'): 'Behavior',
    RegExp(r'TextInputFormatter$'): 'Formatter',
  };

  /// Las clases de [file] que son de una familia, con su sufijo.
  static Map<String, String> _familyOf(FileArchitecture file) => {
    for (final match in RegExp(
      r'class\s+(\w+)(?:<[^{]*?>)?\s+extends\s+(\w+)',
    ).allMatches(file.code))
      for (final MapEntry(:key, :value) in _families.entries)
        if (key.hasMatch(match.group(2)!)) match.group(1)!: value,
  };

  /// [name] sin el sufijo de su familia: lo que nombra el proyecto.
  static String _withoutFamily(FileArchitecture file, String name) {
    final suffix = _familyOf(file)[name];
    return suffix != null && name.endsWith(suffix) && name != suffix
        ? name.substring(0, name.length - suffix.length)
        : name;
  }

  static final RegExp _leveled = RegExp('SubView|PartView');

  static const Set<String> _forbiddenPackages = {
    'hooks_riverpod',
    'flutter_riverpod',
    'riverpod',
    'riverpod_annotation',
    'go_router',
    'url_launcher',
    'file_picker',
  };

  static final List<(RegExp, String)> _forbiddenCode = [
    (
      RegExp(
        r'extends\s+(?:Hook)?Consumer(?:Stateful)?Widget\b|\bConsumerState<|\bConsumer\(',
      ),
      'Consumer',
    ),
    (RegExp(r'\bWidgetRef\b'), 'ref'),
  ];

  static final RegExp _word = RegExp(r'\b[A-Za-z]\w*\b');

  /// Una llamada que pasa el `context`: `FrameComponentShared.of(context)`.
  static final RegExp _contextCall = RegExp(r'\b([A-Z]\w*\.\w+)\(\s*context\b');

  /// El uso de un miembro: `context.showFailure(…)`.
  static final RegExp _memberCall = RegExp(r'\.(\w+)\b');

  /// La carpeta del componente de [path], o `null` si no es de ninguno.
  static String? _componentOf(String path) =>
      RegExp(r'^.*/components/[^/]+/').stringMatch(path);

  /// **Los `of(context)` del proyecto**, como `Clase.método`, cada uno con su
  /// archivo: los métodos estáticos que reciben un `BuildContext` y buscan en
  /// él lo que da una pieza de encima.
  static Map<String, String> _contextReaders(List<FileArchitecture> files) {
    final found = <String, String>{};
    final method = RegExp(r'static\s+[\w<>?, ]+\s+(\w+)\s*\(\s*BuildContext\b');
    final lookup = RegExp(
      'InheritedWidgetOfExactType|findAncestor(?:State|Widget)OfType',
    );

    for (final file in files.where((file) => file.layer == 'interface')) {
      final code = file.codeWithoutText;
      final methods = method.allMatches(code).toList();
      for (final (index, match) in methods.indexed) {
        final end = index + 1 < methods.length
            ? methods[index + 1].start
            : code.length;
        final owner = RegExp(
          r'\bclass\s+(\w+)',
        ).allMatches(code.substring(0, match.start)).lastOrNull?.group(1);
        if (owner != null && lookup.hasMatch(code.substring(match.end, end))) {
          found['$owner.${match.group(1)}'] = file.path;
        }
      }
    }

    return found;
  }

  /// **Los miembros de las extensiones de `BuildContext` que un componente no
  /// puede usar**, cada uno con lo que los hace depender: el núcleo, un paquete
  /// que actúa fuera o un nombre de [foreign]. Se mide el archivo entero de la
  /// extensión, así que una que puede y otra que no van en archivos distintos.
  static Map<String, String> _dependentExtensions(
    List<FileArchitecture> files,
    Map<String, String> foreign,
  ) {
    final found = <String, String>{};
    final extension = RegExp(
      r'^extension\s+(?:\w+\s+)?on\s+BuildContext\s*\{([\s\S]*?)^\}',
      multiLine: true,
    );
    final member = RegExp(
      r'^  (?![ /]|final\b|const\b|static\b)(?:[\w<>?, ]+\s+)?(?:get\s+)?(\w+)'
      r'\s*(?:<[^(]*>)?(?:\(|=>|\{)',
      multiLine: true,
    );

    for (final file in files.where((file) => file.layer == 'interface')) {
      final code = file.codeWithoutText;
      final bodies = extension.allMatches(code).toList();
      if (bodies.isEmpty) {
        continue;
      }
      final what =
          file.importLines
              .map((line) => _forbiddenImport(file, line.$2))
              .nonNulls
              .firstOrNull ??
          _word
              .allMatches(code)
              .map((match) => foreign[match.group(0)!])
              .nonNulls
              .firstOrNull;
      if (what == null) {
        continue;
      }
      for (final body in bodies) {
        for (final match in member.allMatches(body.group(1)!)) {
          found[match.group(1)!] = what;
        }
      }
    }

    return found;
  }

  static String? _forbiddenImport(FileArchitecture file, String raw) {
    if (raw.startsWith('package:') &&
        !raw.startsWith(ScanArchitecture.package)) {
      final package = raw.substring('package:'.length).split('/').first;
      return _forbiddenPackages.contains(package) ? package : null;
    }
    final target = file.resolve(raw);
    if (target == null) {
      return null;
    }
    if (target.startsWith('lib/core/')) {
      return 'core';
    }
    return _foreignToComponent(target);
  }

  /// **La carpeta de [path], si un componente no puede usar lo que guarda**, o
  /// `null`. Lo de otro componente sí, se llame como se llame su carpeta.
  static String? _foreignToComponent(String path) {
    if (path.contains('/components/')) {
      return null;
    }
    for (final folder in const [
      'logic',
      'injections',
      'helpers',
      'dialogs',
      'views',
      'texts',
    ]) {
      if (path.contains('/$folder/')) {
        return folder;
      }
    }
    return null;
  }

  /// Si [code] declara [name] como un campo, un parámetro o una variable suya:
  /// entonces el nombre es suyo, y no el de fuera.
  static bool _declares(String code, String name) => RegExp(
    '\\bthis\\.$name\\b'
    '|\\b(?:final|const|late|var)\\s+(?:[\\w<>?, ]+\\s+)?$name\\s*[;=]',
  ).hasMatch(code);

  static Iterable<FileArchitecture> _views(List<FileArchitecture> files) =>
      files.where(
        (file) =>
            ownersOf(file.path) != null &&
            (file.path.contains('/views/') || file.path.contains('/dialogs/')),
      );

  static Set<String> _widgetClasses(FileArchitecture file) {
    final parents = <String, String>{
      for (final match in RegExp(
        r'class\s+(\w+)(?:<[^{]*?>)?\s+extends\s+(\w+)',
      ).allMatches(file.code))
        match.group(1)!: match.group(2)!,
    };

    bool isWidget(String name, int depth) {
      final parent = parents[name];
      if (parent == null || depth > 8 || parent == 'InheritedWidget') {
        return false;
      }
      return parent.endsWith('Widget') || isWidget(parent, depth + 1);
    }

    return {
      for (final name in parents.keys)
        if (isWidget(name, 0)) name,
    };
  }

  static String? _rootOf(String path) => RegExp(
    r'^lib/interface/(?:pages|layouts)/\w+/',
  ).firstMatch(path)?.group(0);

  /// La puerta de una pantalla: su archivo, y en un layout, sus páginas.
  static bool _opens(String target, String root) {
    final rest = target.substring(root.length);
    return !rest.contains('/') ||
        RegExp(r'^pages/[^/]+\.dart$').hasMatch(rest) ||
        RegExp(r'^pages/\w+/[^/]+\.dart$').hasMatch(rest);
  }

  static bool _isBarrel(FileArchitecture file) => file.code
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .every(
        (line) =>
            line.startsWith('library') ||
            line.startsWith('export ') ||
            line.startsWith('import '),
      );

  static String _pascal(String snake) => snake
      .split('_')
      .map((part) => part[0].toUpperCase() + part.substring(1))
      .join();
}
