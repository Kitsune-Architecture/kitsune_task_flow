import 'scan_architecture.dart';

/// **Las reglas de la interfaz de Flutter**, traducidas a lo que se lee en el
/// texto (Kitsune para pantallas, *Las pruebas de arquitectura de la interfaz*).
///
/// Cada una devuelve sus faltas como `'<regla> · <archivo>[:<línea>] · <qué>'`.
abstract final class FlutterArchitecture {
  /// **El dueño va en el nombre, al final**: el de cada archivo y cada nombre
  /// público de un layout, una página o `shared/` lleva la cadena de su ruta
  /// hasta el primer nivel, con la carpeta de su componente si la tiene. El dueño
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
      final types = _kinds.join('|');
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
  /// su superclase y no por si su nombre dice «View». El nombre solo es la red
  /// para un widget que hereda de otro archivo, donde la superclase no se ve.
  /// **El estado de un widget no es una pieza**: `_<Widget>State` es la otra
  /// mitad de su widget, y hereda de `State<…>`.
  static Set<String> piece(List<FileArchitecture> files) {
    final found = <String>{};

    for (final file in _views(files)) {
      final widgets = _widgetClasses(file);
      final parents = _parentsOf(file);
      for (final name in file.declaredTypes) {
        if (name.startsWith('_') &&
            !_states.contains(parents[name]) &&
            (widgets.contains(name) || name.contains('View')) &&
            !_leveled.hasMatch(name)) {
          found.add('Pieza · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **Las piezas de dentro de un componente no llevan nivel**: se nombran por
  /// su papel, y ninguna clase ni función privada dice `View`, `SubView` ni
  /// `PartView`.
  static Set<String> componentLevel(List<FileArchitecture> files) => {
    for (final file in files.where(
      (file) => file.layer == 'interface' && file.path.contains('/components/'),
    ))
      for (final name in {
        ..._types(file),
        for (final match in RegExp(
          r'^\s*(?:Widget\??|PreferredSizeWidget\??|(?:List|Iterable)<Widget\??>\??)'
          r'\s+(_\w+)\s*[(<]',
          multiLine: true,
        ).allMatches(file.code))
          match.group(1)!,
      })
        if (name.startsWith('_') && _anyLevel.hasMatch(name))
          'Componente · ${file.path} · $name',
  };

  /// **Un nombre con el tipo de una pieza es el principal de su archivo**
  /// (§6.3): en `interface/`, un tipo público que dice ser una lógica, un
  /// componente, una vista… es el que se llama como el archivo, y solo hay
  /// uno. El estado de `TasksLogicShared` es `StateTasksShared`.
  ///
  /// **Si el concepto del archivo se llama como un tipo, esa palabra es el
  /// concepto**: `EdgeLayoutEditor`, de `layout_logic_editor.dart`, no dice
  /// ser un layout.
  static Set<String> principal(List<FileArchitecture> files) {
    final found = <String>{};

    for (final file in files) {
      final chain = chainOf(file.path);
      if (chain == null || _isBarrel(file)) {
        continue;
      }
      final concept = _conceptOf(file.path, chain);
      final kinds = _kinds
          .where((kind) => !concept.contains(kind.toLowerCase()))
          .join('|');
      final tail = chain.skip(1).map(_pascal).join();
      final claims = RegExp('(?:$kinds)$tail\$');
      final main = _pascal(file.path.split('/').last.replaceFirst('.dart', ''));
      for (final name in _types(file)) {
        if (name.startsWith('_')) {
          continue;
        }
        final bare = _withoutFamily(file, name);
        if (bare != main && claims.hasMatch(bare)) {
          found.add('Principal · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **Las palabras del concepto de un archivo**: su nombre sin el tipo y la
  /// cadena del final. El elemento de un dominio no la repite entera
  /// (`layout_logic_editor.dart`), ni el archivo propio de una pantalla
  /// (`editor_page.dart`): tras el tipo puede faltar el primero.
  static Set<String> _conceptOf(String path, List<String> chain) {
    final owners = chain.map((owner) => '_$owner');
    return path
        .split('/')
        .last
        .replaceFirst('.dart', '')
        .replaceFirst(
          RegExp(
            '_(?:${_snakeTypes.join('|')})'
            '(?:${owners.join()}|${owners.skip(1).join()})\$',
          ),
          '',
        )
        .split('_')
        .toSet();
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
  /// proyecto ni a una extensión, sea del tipo que sea, que use algo de eso; no
  /// crea ni hereda algo de otra pieza que lea el `context`; y no busca él
  /// mismo lo que da otra: una búsqueda dice siempre su tipo.
  /// El `of(context)` de su propio componente es suyo.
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
    final (:readers, :members) = _byContext(files, foreign);
    final declaredIn = {
      for (final file in files)
        if (file.layer == 'interface')
          // Lo privado solo se busca desde su archivo.
          for (final name in file.declaredTypes)
            if (!name.startsWith('_')) name: file.path,
    };

    for (final file in files.where(
      (file) => file.layer == 'interface' && file.path.contains('/components/'),
    )) {
      for (final (line, raw) in file.importLines) {
        if (_forbiddenImport(file, raw) case final what?) {
          found.add('Independiente · ${file.path}:$line · $what');
        }
      }
      final code = file.codeWithoutText;
      // Lo de su propio componente es suyo, y una función que declara, también.
      final declared = {
        for (final reader in _contextReaders(file))
          if (reader.owner == null) reader.name,
      };
      bool isOwn(String path) => _componentOf(path) == _componentOf(file.path);
      for (final (call, at) in _calls(code)) {
        if (readers[call] case final path?
            when !isOwn(path) && !declared.contains(call)) {
          found.add(
            'Independiente · ${file.path}:${ScanArchitecture.lineAt(code, at)} · $call',
          );
        }
      }
      for (final (name, at) in _membersUsed(code)) {
        if (members[name] case (:final what, :final path) when !isOwn(path)) {
          found.add(
            'Independiente · ${file.path}:${ScanArchitecture.lineAt(code, at)} · $what · $name',
          );
        }
      }
      for (final match in _lookup.allMatches(code)) {
        final name = match.group(1);
        final path = declaredIn[name];
        // Sin el tipo no se sabe qué busca, así que tiene que decirlo.
        if (name == null || path != null && !isOwn(path)) {
          found.add(
            'Independiente · ${file.path}:${ScanArchitecture.lineAt(code, match.start)} · ${name ?? 'búsqueda sin su tipo'}',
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

  /// **Un ayudante es puro: conoce tipos, no lee estado** (ni un `WidgetRef`,
  /// ni un provider, ni un consumer). Si necesita una decisión del núcleo a
  /// mitad de su trabajo, recibe una función que la da, y el consumer lo lee
  /// la lógica que lo llama (caso F19).
  static Set<String> helper(List<FileArchitecture> files) => {
    for (final file in files)
      if (file.layer == 'interface' && file.path.contains('/helpers/'))
        for (final match in RegExp(
          r'\bWidgetRef\b|\b[a-z]\w*Provider\b|\b\w+ConsumerRule\b',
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

  /// **Nada va de lado** (caso F14): una pieza pública de un ámbito de una
  /// vista —la carpeta de una sub-vista, o su archivo en el `container/` de
  /// la vista— solo la usan ese ámbito y el archivo de su vista. Una sub-vista
  /// no pone otra, ni siquiera su principal: lo que pintan dos es un
  /// componente, y lo que comparten, de la lógica. **En el archivo de la vista,
  /// compone la vista**: no una de sus sub-vistas, que también viven ahí. **Y
  /// la vista pone sub-vistas, no partes**: una parte es de su sub-vista.
  static Set<String> sideways(List<FileArchitecture> files) {
    final found = <String>{};
    final viewFiles = _viewFiles(files);

    for (final file in _views(files)) {
      final place = _placeOf(file.path, viewFiles);
      if (place == null || _isBarrel(file)) {
        continue;
      }
      final names = _shown(file);
      final given = _isGiven(place, files, viewFiles);
      for (final other in files) {
        final there = _placeOf(other.path, viewFiles);
        if (there?.scope == place.scope ||
            given && there?.view == place.view ||
            _isBarrel(other)) {
          continue;
        }
        final view =
            viewFiles.contains(other.path) && other.folder == place.view;
        for (final name in names) {
          for (final use in RegExp('\\b$name\\b').allMatches(other.code)) {
            if (!view) {
              found.add('Lado · ${other.path} · $name');
              break;
            }
            final owner = _ownerAt(other, use.start);
            if (name.contains('PartView') || _leveled.hasMatch(owner)) {
              found.add(
                owner.isEmpty
                    ? 'Lado · ${other.path} · $name'
                    : 'Lado · ${other.path} · $owner · $name',
              );
            }
          }
        }
      }
    }

    return found;
  }

  /// **Quién contiene la posición [at] de [file]**: la última pieza declarada
  /// antes. Una función que devuelve un widget, al principio de una línea, es
  /// ella. En una clase que es un widget, el método que devuelve uno y lleva
  /// nivel, si es el último miembro antes; si no —`build`, un campo, otro
  /// método—, la clase. El estado de un widget cuenta como su widget:
  /// `_FooState` es `_Foo`. **Lo que se declara sin ser una pieza** —una clase
  /// de datos, un `typedef`, un registro— es de la vista: `''`.
  static String _ownerAt(FileArchitecture file, int at) {
    final before = file.code.substring(0, at);
    final top = RegExp(
      r'^(?!(?:import|export|part|library)\b)[A-Za-z_].*$',
      multiLine: true,
    ).allMatches(before).lastOrNull;
    if (top == null) {
      return '';
    }
    final head = top.group(0)!;
    final function = RegExp(
      '^$_widgetReturn\\s+(\\w+)\\s*[(<]',
    ).firstMatch(head);
    if (function != null) {
      return function.group(1)!;
    }
    final type = RegExp(
      r'^(?:(?:abstract|final|base|sealed)\s+)*class\s+(\w+)',
    ).firstMatch(head);
    if (type == null) {
      return '';
    }
    final name = type.group(1)!;
    if (!_widgetClasses(file).contains(name) &&
        !_states.contains(_parentsOf(file)[name])) {
      return '';
    }
    final member = RegExp(
      r'^  (?![}\])/@])\S.*$',
      multiLine: true,
    ).allMatches(before.substring(top.end)).lastOrNull;
    final method = member == null
        ? null
        : RegExp(
            '^  (?:static\\s+)?$_widgetReturn\\s+(?:get\\s+)?(\\w+)\\s*[(<=]',
          ).firstMatch(member.group(0)!);
    if (method != null && _leveled.hasMatch(method.group(1)!)) {
      return method.group(1)!;
    }
    return name.replaceFirst(RegExp(r'State$'), '');
  }

  /// Lo que devuelve una pieza: un `Widget`, también si puede ser nulo, una
  /// lista de ellos o un `PreferredSizeWidget`.
  static const String _widgetReturn =
      r'(?:Widget\??|PreferredSizeWidget\??|(?:List|Iterable)<Widget\??>\??)';

  /// **Una vista a la que solo construye otra vista es un ámbito de esa otra,
  /// o un destino que pone la página** (caso F8). Se cuenta quién la construye
  /// en todo `lib/`, páginas y layouts incluidos, por su nombre o por un
  /// constructor con nombre que declara; un miembro estático, un tipo o un
  /// `with` no la construyen. Si es un solo archivo, y es de otra vista, falla:
  /// la vista de la pantalla (caso F2) la ponen dos o más.
  static Set<String> builtByOne(List<FileArchitecture> files) {
    final viewFiles = _viewFiles(files);
    final found = <String>{};

    for (final file in _views(files)) {
      if (!file.path.contains('/views/') || !viewFiles.contains(file.path)) {
        continue;
      }
      for (final name in _widgetClasses(file)) {
        if (name.startsWith('_') ||
            _leveled.hasMatch(name) ||
            !_anyLevel.hasMatch(name)) {
          continue;
        }
        final named = {
          for (final match in RegExp(
            '^\\s*(?:const\\s+|factory\\s+)?$name\\.(\\w+)\\s*\\(',
            multiLine: true,
          ).allMatches(file.code))
            match.group(1)!,
        };
        final built = RegExp(
          '\\b$name'
          '${named.isEmpty ? '' : '(?:\\.(?:${named.join('|')}))?'}'
          '\\s*\\(',
        );
        final builders = [
          for (final other in files)
            if (other.path != file.path &&
                !_isBarrel(other) &&
                built.hasMatch(other.code))
              other,
        ];
        if (builders.length != 1) {
          continue;
        }
        final builder = builders.single.path;
        final inViews =
            builder.contains('/views/') || builder.contains('/dialogs/');
        final ownScope =
            !viewFiles.contains(builder) &&
            builder.startsWith('${file.folder}/');
        if (inViews && !ownScope) {
          found.add(
            'Vista · $builder · $name · sub-vista de quien la pone, o la pone la página',
          );
        }
      }
    }

    return found;
  }

  /// **Nada se mezcla** (caso F16): en `views/` y `dialogs/` no se declara
  /// ningún `mixin`. Lo que repiten los estados de dos vistas va a la lógica,
  /// a un componente o a cada una.
  static Set<String> mixin(List<FileArchitecture> files) => {
    for (final file in _views(files))
      for (final match in RegExp(
        r'^(?:base\s+)?mixin\s+(\w+)',
        multiLine: true,
      ).allMatches(file.code))
        'Mixin · ${file.path} · ${match.group(1)}',
  };

  /// **Una pieza pública de una vista la usa otro archivo** (caso F15): la que
  /// solo usa el suyo es privada, con `_`. Que la nombre una prueba no la
  /// hace pública: si una prueba necesita ver una pieza sola, esa pieza es un
  /// ámbito, con su archivo.
  static Set<String> hidden(List<FileArchitecture> files) {
    final found = <String>{};

    for (final file in _views(files)) {
      if (_isBarrel(file)) {
        continue;
      }
      final widgets = _widgetClasses(file);
      for (final name in _shown(file)) {
        final piece =
            widgets.contains(name) ||
            _anyLevel.hasMatch(name) ||
            !file.declaredTypes.contains(name);
        if (piece &&
            !files.any(
              (other) =>
                  other != file && RegExp('\\b$name\\b').hasMatch(other.code),
            )) {
          found.add('Privada · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **Una pieza de una vista no tiene miembros estáticos públicos, salvo su
  /// entrada** (caso F15). Lo que otros usan sin ser una pieza —un nombre, una
  /// lista, una constante— es un ayudante de su pantalla (caso F1), o de la
  /// lógica si es una acción; lo que solo usa ella, privado; y que lo use una
  /// prueba no lo hace público. **Su entrada** es lo que construye la propia
  /// pieza, también por un constructor con nombre, como el `open` de un
  /// diálogo que lo enseña.
  static Set<String> staticMember(List<FileArchitecture> files) {
    final found = <String>{};

    for (final file in _views(files)) {
      final pieces = _widgetClasses(file);
      for (final type in RegExp(
        r'^(?:(?:abstract|final|base|sealed)\s+)*class\s+([A-Z]\w*)',
        multiLine: true,
      ).allMatches(file.code)) {
        final piece = type.group(1)!;
        if (!pieces.contains(piece)) {
          continue;
        }
        final body = _bodyAt(file.code, type.start, block: true);
        for (final match in RegExp(
          r'^\s*static\s+(?:(?:const|final|late)\s+)*(?:[\w<>?,.() ]+?\s+)?'
          r'([a-z]\w*)\s*(?:=|;|\(|<|=>)',
          multiLine: true,
        ).allMatches(body)) {
          final head = body.substring(match.end);
          final arrow = head.indexOf('=>');
          final brace = head.indexOf('{');
          final member = _bodyAt(
            body,
            match.start,
            block: brace >= 0 && (arrow < 0 || brace < arrow),
          );
          if (!RegExp('\\b$piece(?:\\.\\w+)?\\s*[(<]').hasMatch(member)) {
            found.add('Estático · ${file.path} · $piece.${match.group(1)}');
          }
        }
      }
    }

    return found;
  }

  /// **Lo que se declara suelto en una vista y es público es una pieza o una
  /// entrada** (caso F17): una función que devuelve un widget, o un grupo de
  /// valores con widgets dentro, o **la entrada de un diálogo**: la función que lo abre construyendo una pieza de su archivo.
  /// Una función de una vista que construye sus piezas para meterlas en la
  /// lista de otro no es una entrada: ahí compone quien compone. **Lo demás
  /// tiene su sitio fuera**: un cálculo, en un ayudante; lo que lee la lógica,
  /// en ella; lo que pone piezas en la lista de otro, en quien compone; y lo
  /// que solo usa su archivo —también lo que pinta en un `Canvas`—, privado. Se
  /// mira lo que declara, no quién lo usa, como en [staticMember].
  static Set<String> loose(List<FileArchitecture> files) {
    final found = <String>{};

    for (final file in _views(files)) {
      if (_isBarrel(file)) {
        continue;
      }
      final pieces = _widgetClasses(file);
      final painted = publicNames(file);
      for (final (name, start) in _looseNames(file)) {
        if (painted.contains(name) || _givesPieces(file.code, start)) {
          continue;
        }
        final member = _bodyAt(file.code, start, block: true);
        final entry =
            file.path.contains('/dialogs/') &&
            pieces.any(
              (piece) =>
                  RegExp('\\b$piece(?:\\.\\w+)?\\s*[(<]').hasMatch(member),
            );
        if (!entry) {
          found.add('Suelto · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **Lo público que [file] declara suelto**, fuera de un tipo: sus
  /// funciones, sus getters y sus variables, con dónde empieza su nombre. Se
  /// lee cada línea que empieza en la primera columna y no abre un tipo, una
  /// directiva ni un comentario: el nombre es el último antes del primer `(`,
  /// `=` o `;`, sin sus genéricos. Así un tipo de vuelta que ocupa varias
  /// líneas, como un registro, deja el nombre al principio de la suya.
  static List<(String, int)> _looseNames(FileArchitecture file) => [
    for (final line in RegExp(
      r'^(?![\s/@})\]]|(?:import|export|part|library|class|mixin|extension|'
      r'enum|typedef|abstract|sealed|base|interface)\b|final\s+class\b).+$',
      multiLine: true,
    ).allMatches(file.code))
      if (RegExp(
            r'([A-Za-z_$][\w$]*)\s*(?:<[^()=;]*>)?\s*$',
          ).firstMatch(line.group(0)!.split(RegExp(r'[(=;]')).first)
          case final name?
          when RegExp(r'^[a-z]').hasMatch(name.group(1)!) &&
              line.group(0)!.contains(RegExp(r'[(=;]')))
        (name.group(1)!, line.start + name.start),
  ];

  /// **El archivo de una vista o de un diálogo**, por su nivel:
  /// `task_list_view_project_detail.dart`, `text_dialog_shared.dart`. Uno de
  /// una sub-vista o de una parte, no.
  static final RegExp _viewFile = RegExp(
    r'^(?!.*_(?:sub|part)_view_)\w+_(?:view|dialog)_\w+\.dart$',
  );

  /// **Los archivos de las vistas y de los diálogos.** Un ámbito se reconoce por
  /// su sitio, no por su nombre (F20): en el `container/` de la carpeta de una
  /// vista también lleva `_view_`, y es un ámbito. Un barril normal no es una
  /// vista, y lo que agrupa su `container/` son varias vistas.
  static Set<String> _viewFiles(List<FileArchitecture> files) {
    final named = {
      for (final file in _views(files))
        if (_viewFile.hasMatch(file.path.split('/').last) && !_isBarrel(file))
          file.path,
    };
    final folders = {for (final path in named) _folderOf(path)};
    return {
      for (final path in named)
        if (!_folderOf(path).endsWith('/container') ||
            !folders.contains(_folderOf(_folderOf(path))))
          path,
    };
  }

  static String _folderOf(String path) =>
      path.substring(0, path.lastIndexOf('/'));

  /// **Si la función suelta que se llama en [start] devuelve piezas**, solas o
  /// dentro de otra cosa, como un registro con las de una capa (F17). Lo dice lo
  /// que devuelve, no su nombre.
  static bool _givesPieces(String code, int start) {
    final function = RegExp(r'\w+\s*(?:<[^()=;]*>)?\s*\(');
    if (function.matchAsPrefix(code, start) == null) {
      return false;
    }
    final before = code.substring(0, start).trimRight();
    final previous = RegExp(
      r'^(?:\}|.*;|\s*)$',
      multiLine: true,
    ).allMatches(before).lastOrNull;
    return RegExp(
      r'\b(?:Widget|PreferredSizeWidget)\b',
    ).hasMatch(before.substring(previous?.end ?? 0));
  }

  /// **Si el ámbito [place] es solo el tipo con que la vista pasa datos a sus
  /// sub-vistas**: no declara ninguna pieza, y el archivo de la vista lo usa.
  static bool _isGiven(
    ({String view, String scope}) place,
    List<FileArchitecture> files,
    Set<String> viewFiles,
  ) {
    final own = [
      for (final file in files)
        if (!_isBarrel(file) &&
            _placeOf(file.path, viewFiles)?.scope == place.scope)
          file,
    ];
    final names = {for (final file in own) ..._shown(file)};
    return own.every((file) => _widgetClasses(file).isEmpty) &&
        !names.any((name) => name.startsWith(RegExp('[a-z]'))) &&
        files.any(
          (file) =>
              viewFiles.contains(file.path) &&
              file.folder == place.view &&
              names.any((name) => RegExp('\\b$name\\b').hasMatch(file.code)),
        );
  }

  /// **La vista y el ámbito de un archivo de una sub-vista**: la vista es la
  /// carpeta más cercana que tiene el archivo de una vista; el ámbito, la
  /// carpeta que cuelga de ella o, en su `container/`, el archivo mismo.
  /// `null` si es el archivo de una vista, o si no es de una.
  static ({String view, String scope})? _placeOf(
    String path,
    Set<String> viewFiles,
  ) {
    if (viewFiles.contains(path)) {
      return null;
    }
    final views = {for (final view in viewFiles) _folderOf(view)};
    var folder = path.substring(0, path.lastIndexOf('/'));
    while (folder.contains('/views/') || folder.contains('/dialogs/')) {
      if (views.contains(folder)) {
        final rest = path.substring(folder.length + 1).split('/');
        return (
          view: folder,
          scope: rest.length == 1 || rest.first == 'container'
              ? path
              : '$folder/${rest.first}',
        );
      }
      folder = folder.substring(0, folder.lastIndexOf('/'));
    }
    return null;
  }

  /// Los nombres públicos de [file] que pinta o que son una pieza: los de
  /// [publicNames], sin sus extensiones, que no se usan por su nombre, **y las
  /// funciones sueltas que devuelven piezas** dentro de otra cosa, como
  /// un registro con los widgets de una capa (caso F17).
  static Set<String> _shown(FileArchitecture file) => {
    ...publicNames(file).difference({
      for (final match in RegExp(
        r'^extension\s+(\w+)\s+on\b',
        multiLine: true,
      ).allMatches(file.code))
        match.group(1)!,
    }),
    for (final (name, start) in _looseNames(file))
      if (_givesPieces(file.code, start)) name,
  };

  /// **La cadena de dueños de un archivo**, del más cercano al primer nivel:
  /// `[task_list, project_detail]` para una vista de `project_detail`,
  /// `[message, shared]` para lo de un componente compartido, `[dates, home]`
  /// para un ayudante de `helpers/dates/` del layout `home`, o `null` si el
  /// archivo no es de una pantalla ni de `shared/`. **Las carpetas de dominio
  /// cuentan en cualquier estructura** (R39), no solo en las vistas y los
  /// componentes.
  static List<String>? chainOf(String path) {
    final owners = ownersOf(path);
    final root = _ownersRootOf(path);
    if (owners == null || root == null) {
      return null;
    }
    // `<estructura>/<dominio>/…/<archivo>`: lo que hay entre la estructura y
    // el archivo son sus dominios.
    final rest = path.substring(root.length).split('/');
    if (rest.length < 3) {
      return owners;
    }
    final chain = [
      ...rest
          .sublist(1, rest.length - 1)
          .where((folder) => folder != 'container')
          .toList()
          .reversed,
      ...owners,
    ];
    // El dueño no se nombra a sí mismo: la lógica propia de una página vive
    // en `logic/<página>/`, y su nombre no repite la página.
    return [
      for (var i = 0; i < chain.length; i++)
        if (i == 0 || chain[i] != chain[i - 1]) chain[i],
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

  /// La carpeta de los dueños de [path]: la de su página, la de su pantalla o
  /// `shared/`. Lo que cuelga de ella son sus estructuras.
  static String? _ownersRootOf(String path) => RegExp(
    r'^lib/interface/(?:shared/|layouts/\w+/pages/\w+/|(?:pages|layouts)/\w+/)',
  ).firstMatch(path)?.group(0);

  /// **Los nombres públicos de un archivo**: sus tipos, sus `mixin`, sus
  /// extensiones y las funciones que devuelven una pieza. Las demás hacen
  /// algo o calculan un valor, y se nombran como se dice en el idioma del
  /// código (§6.4).
  static Set<String> publicNames(FileArchitecture file) => {
    ..._types(file).where((name) => !name.startsWith('_')),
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

  /// Los tipos que declara [file], **con sus `mixin`**: un mixin también es un
  /// nombre que se hereda, y lleva su orden como una clase.
  static Set<String> _types(FileArchitecture file) => {
    ...file.declaredTypes,
    for (final match in RegExp(
      r'^\s*(?:base\s+)?mixin\s+(?!class\b)(\w+)',
      multiLine: true,
    ).allMatches(file.code))
      match.group(1)!,
  };

  static const List<String> _kinds = [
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

  /// Una búsqueda hacia arriba de Flutter, con el tipo que busca, si lo dice.
  static final RegExp _lookup = RegExp(
    r'\b(?:(?:dependOn|get|getElementFor)InheritedWidgetOfExactType'
    r'|find(?:Root)?Ancestor(?:State|Widget|RenderObject)Of(?:Exact)?Type'
    r'|inheritFrom)\b'
    r'(?:\s*<\s*(?:\w+\.)?(\w+))?',
  );

  /// Una extensión: lo que amplía y su cuerpo.
  static final RegExp _extension = RegExp(
    r'^extension\s+(?:\w+\s*(?:<[^{]*?>)?\s+)?on\s+(\w+)[^{]*\{([\s\S]*?)^\}',
    multiLine: true,
  );

  /// Lo que [code] nombra: `Clase.método` y su `Clase`, una función suelta, y
  /// `extends Clase` si la hereda. **No importa qué le pasa**: en un `builder`,
  /// el `context` se llama de otra forma.
  static Iterable<(String, int)> _calls(String code) => [
    for (final match in RegExp(
      r'(?<![\w.])(?:(_?[A-Z]\w*)(?:\.[a-z_]\w*)?|[a-z_]\w*)\b',
    ).allMatches(code)) ...[
      (match.group(0)!, match.start),
      if (match.group(1) case final type? when type != match.group(0))
        (type, match.start),
    ],
    for (final match in RegExp(r'\bextends\s+(\w+)').allMatches(code))
      ('extends ${match.group(1)}', match.start),
  ];

  /// Los miembros que usa [code]: `context.showFailure(…)` y, dentro de una
  /// extensión, también `showFailure(…)`.
  static Iterable<(String, int)> _membersUsed(String code) => [
    for (final match in RegExp(r'\.(\w+)\b').allMatches(code))
      (match.group(1)!, match.start),
    for (final body in _extension.allMatches(code))
      for (final match in RegExp(
        r'(?<![\w.])[a-z]\w*\b',
      ).allMatches(body.group(0)!))
        (match.group(0)!, body.start + match.start),
  ];

  /// La carpeta del componente de [path], o `null` si no es de ninguno.
  static String? _componentOf(String path) =>
      RegExp(r'^.*/components/[^/]+/').stringMatch(path);

  /// **Lo que un componente no puede alcanzar por el `context`**:
  ///
  /// - `readers`: los `of(context)` del proyecto, cada uno con su archivo
  ///   ([_contextReaders]), si buscan en él lo que da una pieza del proyecto.
  /// - `members`: los miembros de las extensiones que dependen del núcleo, de un
  ///   paquete que actúa fuera o de un nombre de [foreign]. **De cualquier tipo
  ///   que un componente pueda tener**: `BuildContext`, `String`…; las de un
  ///   tipo del núcleo o de una vista no, porque no le llega ninguno. Se mide el archivo entero
  ///   de la extensión, así que una que puede y otra que no van en archivos
  ///   distintos.
  ///
  /// **Los dos siguen la cadena hasta el final**: también lo es lo que usa otro
  /// que ya lo es, sea un `of` o un miembro. Por eso se cuentan juntos, y se
  /// repite hasta que no sale ninguno nuevo.
  static ({
    Map<String, String> readers,
    Map<String, ({String what, String path})> members,
  })
  _byContext(List<FileArchitecture> files, Map<String, String> foreign) {
    final readers = <String, String>{};
    final members = <String, ({String what, String path})>{};
    final declared = {
      for (final file in files)
        if (file.layer == 'interface') ...file.declaredTypes,
    };

    // Lo que hace que [code], de la clase [owner], dependa: lo que busca, un
    // `of` o un miembro que ya dependen.
    String? reason(String code, String path, {String? owner}) {
      for (final match in _lookup.allMatches(code)) {
        // Lo que da un widget de Flutter no es del proyecto.
        if (match.group(1) case final name
            when name == null || declared.contains(name)) {
          return name ?? 'context';
        }
      }
      for (final (call, _) in _calls(code)) {
        if (readers.containsKey(_private(call, path))) {
          return call;
        }
        if (readers.containsKey('$owner.$call')) {
          return '$owner.$call';
        }
      }
      for (final (name, _) in _membersUsed(code)) {
        if (members[name] case final member?) {
          return member.what;
        }
      }
      return null;
    }

    final interface = [
      for (final file in files)
        if (file.layer == 'interface') file,
    ];
    final units = [for (final file in interface) ..._contextReaders(file)];
    final unreachable = {
      for (final file in files)
        if (file.layer == 'core' || _foreignToComponent(file.path) != null)
          ...file.declaredTypes,
    };
    final extensions = [
      for (final file in interface)
        if (_extensionMembers(file, unreachable) case final names
            when names.isNotEmpty)
          (file: file, names: names),
    ];

    for (var size = -1; size != readers.length + members.length;) {
      size = readers.length + members.length;
      for (final (:path, :owner, :name, :body) in units) {
        final call = _private(name, path);
        if (!readers.containsKey(call) &&
            reason(body, path, owner: owner) != null) {
          readers[call] = path;
        }
      }
      for (final (:file, :names) in extensions) {
        if (names.every(members.containsKey)) {
          continue;
        }
        final what =
            file.importLines
                .map((line) => _forbiddenImport(file, line.$2))
                .nonNulls
                .firstOrNull ??
            _word
                .allMatches(file.codeWithoutText)
                .map((match) => foreign[match.group(0)!])
                .nonNulls
                .firstOrNull ??
            reason(file.codeWithoutText, file.path);
        if (what != null) {
          for (final name in names) {
            members[name] = (what: what, path: file.path);
          }
        }
      }
    }

    return (readers: readers, members: members);
  }

  /// Lo privado solo existe en su archivo.
  static String _private(String name, String path) =>
      RegExp(r'(?:^|\s)_').hasMatch(name) ? '$path $name' : name;

  /// **Lo de [file] que puede leer el `context` por otro**, con el código que lo
  /// diría:
  ///
  /// - un método estático, una función suelta o un constructor que reciben un
  ///   `BuildContext`, como `Clase.método`, `función` o `Clase`;
  /// - una clase que lo guarda en un campo, como `Clase`;
  /// - lo que se hereda: un mixin, como `Mixin`, y una clase, como
  ///   `extends Clase`. Usar un widget que lee lo suyo no es heredarlo.
  static Iterable<({String path, String? owner, String name, String body})>
  _contextReaders(FileArchitecture file) sync* {
    final code = file.codeWithoutText;
    const group = r'\((?:[^()]|\([^()]*\))*\)';
    const context = r'(?=\([^()]*(?:\([^()]*\)[^()]*)*?\bBuildContext\b)';
    final method = RegExp(
      '^(?: +(static)\\s|(?=[A-Za-z(]))(?:[^;={}()]|$group)*?'
      '\\b(\\w+)\\s*(?:<[^()]*>)?$context($group)',
      multiLine: true,
    );
    final type = RegExp(
      r'^(?:\w+\s+)*?(mixin\s+class|class|mixin|enum|extension)\s+(\w+)',
      multiLine: true,
    );

    for (final match in method.allMatches(code)) {
      final name = match.group(2)!;
      final owner = match.group(1) == null
          ? null
          : type
                .allMatches(code.substring(0, match.start))
                .lastOrNull
                ?.group(2);
      yield (
        path: file.path,
        owner: owner,
        name: owner == null ? name : '$owner.$name',
        body: _bodyAt(code, match.end),
      );
    }
    for (final match in type.allMatches(code)) {
      final (kind, name) = (match.group(1)!, match.group(2)!);
      // Con su cabecera: lo que hereda también lo lee.
      final body = _bodyAt(code, match.start, block: true);
      final constructor = RegExp(
        '^ +(?:(?:const|factory)\\s+)*($name(?:\\.\\w+)?)\\s*$context$group',
        multiLine: true,
      );
      for (final made in constructor.allMatches(body)) {
        yield (
          path: file.path,
          owner: name,
          name: made.group(1)!,
          body: _bodyAt(body, made.end),
        );
      }
      final keeps = RegExp(r'\bBuildContext\??\s+\w+\s*;').hasMatch(body);
      if (keeps || kind.startsWith('mixin')) {
        yield (path: file.path, owner: name, name: name, body: body);
      }
      if (kind.endsWith('class')) {
        yield (path: file.path, owner: name, name: 'extends $name', body: body);
      }
    }
  }

  /// El cuerpo que empieza en [start]: hasta su `;` o, si es un [block], hasta la
  /// llave que lo cierra.
  static String _bodyAt(String code, int start, {bool? block}) {
    block ??=
        RegExp(r'\s*(?:async\*?|sync\*)?\s*\{').matchAsPrefix(code, start) !=
        null;
    var depth = 0;
    for (var at = start; at < code.length; at++) {
      final char = code[at];
      if ('([{'.contains(char)) {
        depth++;
      } else if (')]}'.contains(char)) {
        depth--;
      }
      if (depth == 0 && (char == ';' || block && char == '}')) {
        return code.substring(start, at + 1);
      }
    }
    return code.substring(start);
  }

  /// Los miembros de las extensiones de [file] sobre un tipo que un componente
  /// puede tener: ninguno de [unreachable].
  static List<String> _extensionMembers(
    FileArchitecture file,
    Set<String> unreachable,
  ) => [
    for (final body in _extension.allMatches(file.codeWithoutText))
      if (!unreachable.contains(body.group(1)))
        for (final match in RegExp(
          r'^  (?![ /]|final\b|const\b|static\b)(?:[\w<>?, ]+\s+)?(?:get\s+)?(\w+)'
          r'\s*(?:<[^(]*>)?(?:\(|=>|\{)',
          multiLine: true,
        ).allMatches(body.group(2)!))
          match.group(1)!,
  ];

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

  /// La superclase de cada clase de [file], si la dice.
  static Map<String, String> _parentsOf(FileArchitecture file) => {
    for (final match in RegExp(
      r'class\s+(\w+)(?:<[^{]*?>)?\s+extends\s+(\w+)',
    ).allMatches(file.code))
      match.group(1)!: match.group(2)!,
  };

  /// Las superclases del estado de un widget, de Flutter y de Riverpod.
  static const Set<String> _states = {'State', 'ConsumerState'};

  /// Un nombre de nivel como segmento, no dentro de otra palabra: `_ImageView`
  /// sí, `_ViewportFrame` no.
  static final RegExp _anyLevel = RegExp(r'View(?![a-z])');

  static Set<String> _widgetClasses(FileArchitecture file) {
    final parents = _parentsOf(file);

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
