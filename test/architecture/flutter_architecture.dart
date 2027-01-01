import 'scan_architecture.dart';

/// **The rules of the Flutter interface**, translated into what is read in the
/// text (Kitsune for screens, *The architecture tests of the interface*).
///
/// Each one returns its faults as `'<rule> · <file>[:<line>] · <what>'`.
abstract final class FlutterArchitecture {
  /// **The owner goes in the name, at the end**: that of each file and each
  /// public name of a layout, a page or `shared/` carries the chain of its path
  /// up to the first level, with the folder of its component if it has one. The
  /// owner does not name itself, and in a class of a Flutter family it goes
  /// before its suffix (`SaveSummaryEditorIntent`).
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

      // `<Concept><Type><Owner>`: the name ends in the chain of owners…
      final suffix = RegExp(
        '${_pascal(head)}(?:$types)?${tail.map(_pascal).join()}\$',
      );
      // …or it is that of the owner itself, which does not name itself.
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
        found.add('Owner · ${file.path}');
      }

      for (final name in publicNames(file)) {
        final bare = _withoutFamily(file, name);
        final pascal = bare[0].toUpperCase() + bare.substring(1);
        if (!suffix.hasMatch(pascal) && !own.hasMatch(pascal)) {
          found.add('Owner · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **A class of a family that Flutter always names the same ends like it**
  /// (§6.5): `_SaveSummaryIntent`, not `_IntentSaveSummary`.
  static Set<String> family(List<FileArchitecture> files) => {
    for (final file in files)
      if (file.layer == 'interface')
        for (final MapEntry(:key, :value) in _familyOf(file).entries)
          if (!key.endsWith(value)) 'Family · ${file.path} · $key · $value',
  };

  /// **A piece of a screen is only used by its screen**: nothing outside a
  /// layout or a page imports what is inside, except its door (the file of the
  /// screen and, in a layout, its pages). **Nor exports it**: through the
  /// barrel above, `pages.dart`, it would go out to everyone.
  static Set<String> foreign(List<FileArchitecture> files) => {
    for (final file in files)
      for (final target in file.ownReferences)
        if (_rootOf(target) case final root?
            when root != _rootOf(file.path) && !_opens(target, root))
          'Foreign · ${file.path} · $target',
  };

  /// **The door of a screen only lets its pages out**: a layout exports its
  /// pages, because the router has to name them, and a page exports nothing of
  /// its own. What it exported would be reached through its barrel from
  /// anywhere, and [foreign] would not see it.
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
          found.add('Door · ${file.path} · $target');
        }
      }
    }

    return found;
  }

  /// **Every private method or function of a view or a dialog that returns a
  /// widget carries the name of its level** (`SubView`, `PartView`).
  static Set<String> level(List<FileArchitecture> files) => {
    for (final file in _views(files))
      for (final match in RegExp(
        r'^\s*(?:Widget\??|PreferredSizeWidget\??|(?:List|Iterable)<Widget\??>\??)'
        r'\s+(_\w+)\s*[(<]',
        multiLine: true,
      ).allMatches(file.code))
        if (!_leveled.hasMatch(match.group(1)!))
          'Level · ${file.path} · ${match.group(1)}',
  };

  /// **Every private class of a view that is a widget says its level**, by its
  /// superclass and not by whether its name says "View". The name is only the
  /// net for a widget that inherits from another file, where the superclass is
  /// not seen. **The state of a widget is not a piece**: `_<Widget>State` is
  /// the other half of its widget, and inherits from `State<…>`.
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
          found.add('Piece · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **The pieces inside a component carry no level**: they are named by their
  /// role, and no private class or function says `View`, `SubView` or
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
          'Component · ${file.path} · $name',
  };

  /// **A name with the type of a piece is the main one of its file** (§6.3): in
  /// `interface/`, a public type that says it is a logic, a component, a view…
  /// is the one named like the file, and there is only one. The state of
  /// `TasksLogicShared` is `StateTasksShared`.
  ///
  /// **If the concept of the file is named like a type, that word is the
  /// concept**: `EdgeLayoutEditor`, from `layout_logic_editor.dart`, does not
  /// say it is a layout.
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
          found.add('Main · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **The words of the concept of a file**: its name without the type and the
  /// chain at the end. The element of a domain does not repeat it whole
  /// (`layout_logic_editor.dart`), nor does a screen's own file
  /// (`editor_page.dart`): after the type the first one may be missing.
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

  /// **No part reads the logic**: if it needs it, it is a sub-view.
  static Set<String> part(List<FileArchitecture> files) => {
    for (final file in files)
      for (final match in RegExp(
        r'class\s+(_?\w*PartView\w*)\s+extends\s+(?:Hook)?Consumer',
      ).allMatches(file.code))
        'Part · ${file.path} · ${match.group(1)}',
  };

  /// **A component is independent**: it does not use the core, a logic, an
  /// injection, a helper, a dialog, a view, the texts of the project, the
  /// package of the state or one that acts outside; and it is not a `Consumer`
  /// nor receives a `ref`. **Nor through another**: it does not call an
  /// `of(context)` of the project nor an extension, of whatever type, that uses
  /// any of that; it does not create or inherit something of another piece that
  /// reads the `context`; and it does not itself look up what another gives: a
  /// lookup always says its type. The `of(context)` of its own component is its
  /// own.
  ///
  /// **What is looked at is the names it uses, not the barrel it comes in
  /// through**: a component enters `shared/` through `shared_interface.dart`,
  /// like everyone (§3.3), and that barrel also brings what it cannot use.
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
          // What is private is only looked up from its file.
          for (final name in file.declaredTypes)
            if (!name.startsWith('_')) name: file.path,
    };

    for (final file in files.where(
      (file) => file.layer == 'interface' && file.path.contains('/components/'),
    )) {
      for (final (line, raw) in file.importLines) {
        if (_forbiddenImport(file, raw) case final what?) {
          found.add('Independent · ${file.path}:$line · $what');
        }
      }
      final code = file.codeWithoutText;
      // What belongs to its own component is its own, and so is a function it
      // declares.
      final declared = {
        for (final reader in _contextReaders(file))
          if (reader.owner == null) reader.name,
      };
      bool isOwn(String path) => _componentOf(path) == _componentOf(file.path);
      for (final (call, at) in _calls(code)) {
        if (readers[call] case final path?
            when !isOwn(path) && !declared.contains(call)) {
          found.add(
            'Independent · ${file.path}:${ScanArchitecture.lineAt(code, at)} · $call',
          );
        }
      }
      for (final (name, at) in _membersUsed(code)) {
        if (members[name] case (:final what, :final path) when !isOwn(path)) {
          found.add(
            'Independent · ${file.path}:${ScanArchitecture.lineAt(code, at)} · $what · $name',
          );
        }
      }
      for (final match in _lookup.allMatches(code)) {
        final name = match.group(1);
        final path = declaredIn[name];
        // Without the type it is not known what it looks up, so it has to say
        // it.
        if (name == null || path != null && !isOwn(path)) {
          found.add(
            'Independent · ${file.path}:${ScanArchitecture.lineAt(code, match.start)} · ${name ?? 'lookup without its type'}',
          );
        }
      }
      for (final match in _word.allMatches(code)) {
        final name = match.group(0)!;
        if (foreign[name] case final what? when !_declares(code, name)) {
          found.add(
            'Independent · ${file.path}:${ScanArchitecture.lineAt(code, match.start)} · $what · $name',
          );
        }
      }
      for (final (pattern, what) in _forbiddenCode) {
        for (final match in pattern.allMatches(file.code)) {
          found.add(
            'Independent · ${file.path}:${ScanArchitecture.lineAt(file.code, match.start)} · $what',
          );
        }
      }
    }

    return found;
  }

  /// **A helper is pure: it knows types, it does not read state** (neither a
  /// `WidgetRef`, nor a provider, nor a consumer). If it needs a decision of
  /// the core halfway through its work, it receives a function that gives it,
  /// and the consumer is read by the logic that calls it (case F19).
  static Set<String> helper(List<FileArchitecture> files) => {
    for (final file in files)
      if (file.layer == 'interface' && file.path.contains('/helpers/'))
        for (final match in RegExp(
          r'\bWidgetRef\b|\b[a-z]\w*Provider\b|\b\w+ConsumerRule\b',
        ).allMatches(file.code))
          'Helper · ${file.path}:${ScanArchitecture.lineAt(file.code, match.start)} · ${match.group(0)}',
  };

  /// **A logic does not know the pieces**: it imports no views, components or
  /// dialogs, nor names them.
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
          found.add('Logic · ${file.path}:$line · $target');
        }
      }
      if (names.isEmpty) {
        continue;
      }
      for (final match in named.allMatches(file.code)) {
        found.add(
          'Logic · ${file.path}:${ScanArchitecture.lineAt(file.code, match.start)} · ${match.group(1)}',
        );
      }
    }

    return found;
  }

  /// **Nothing goes sideways** (case F14): a public piece of a scope of a view
  /// (the folder of a sub-view, or its file in the `container/` of the view) is
  /// only used by that scope and the file of its view. A sub-view does not
  /// place another, not even its main one: what two paint is a component, and
  /// what they share comes from the logic. **In the file of the view, the view
  /// composes**: not one of its sub-views, which also live there. **And the
  /// view places sub-views, not parts**: a part belongs to its sub-view.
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
              found.add('Side · ${other.path} · $name');
              break;
            }
            final owner = _ownerAt(other, use.start);
            if (name.contains('PartView') || _leveled.hasMatch(owner)) {
              found.add(
                owner.isEmpty
                    ? 'Side · ${other.path} · $name'
                    : 'Side · ${other.path} · $owner · $name',
              );
            }
          }
        }
      }
    }

    return found;
  }

  /// **Who contains the position [at] of [file]**: the last piece declared
  /// before. A function that returns a widget, at the start of a line, is it.
  /// In a class that is a widget, the method that returns one and carries a
  /// level, if it is the last member before; if not (`build`, a field, another
  /// method), the class. The state of a widget counts as its widget:
  /// `_FooState` is `_Foo`. **What is declared without being a piece** (a data
  /// class, a `typedef`, a record) belongs to the view: `''`.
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

  /// What returns a piece: a `Widget`, also if it can be null, a list of them
  /// or a `PreferredSizeWidget`.
  static const String _widgetReturn =
      r'(?:Widget\??|PreferredSizeWidget\??|(?:List|Iterable)<Widget\??>\??)';

  /// **A view that only another view builds is a scope of that other one, or a
  /// destination that the page places** (case F8). Who builds it is counted in
  /// the whole of `lib/`, pages and layouts included, by its name or by a named
  /// constructor it declares; a static member, a type or a `with` do not build
  /// it. If it is a single file, and it is of another view, it fails: the view
  /// of the screen (case F2) is placed by two or more.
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
            'View · $builder · $name · sub-view of who places it, or the page places it',
          );
        }
      }
    }

    return found;
  }

  /// **Nothing is mixed in** (case F16): in `views/` and `dialogs/` no `mixin`
  /// is declared. What the states of two views repeat goes to the logic, to a
  /// component or to each of them.
  static Set<String> mixin(List<FileArchitecture> files) => {
    for (final file in _views(files))
      for (final match in RegExp(
        r'^(?:base\s+)?mixin\s+(\w+)',
        multiLine: true,
      ).allMatches(file.code))
        'Mixin · ${file.path} · ${match.group(1)}',
  };

  /// **A public piece of a view is used by another file** (case F15): the one
  /// only its own file uses is private, with `_`. A test naming it does not
  /// make it public: if a test needs to see a piece on its own, that piece is a
  /// scope, with its file.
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
          found.add('Private · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **A piece of a view has no public static members, except its entry** (case
  /// F15). What others use without being a piece (a name, a list, a constant)
  /// is a helper of its screen (case F1), or belongs to the logic if it is an
  /// action; what only it uses, private; and a test using it does not make it
  /// public. **Its entry** is what builds the piece itself, also through a
  /// named constructor, like the `open` of a dialog that shows it.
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
            found.add('Static · ${file.path} · $piece.${match.group(1)}');
          }
        }
      }
    }

    return found;
  }

  /// **What is declared loose in a view and is public is a piece or an entry**
  /// (case F17): a function that returns a widget, or a group of values with
  /// widgets inside, or **the entry of a dialog**: the function that opens it
  /// by building a piece of its file. A function of a view that builds its
  /// pieces to put them in the list of another is not an entry: there, whoever
  /// composes composes. **The rest has its place outside**: a calculation, in a
  /// helper; what reads the logic, in it; what puts pieces in the list of
  /// another, in whoever composes; and what only its file uses (also what it
  /// paints on a `Canvas`), private. What is looked at is what it declares, not
  /// who uses it, as in [staticMember].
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
          found.add('Loose · ${file.path} · $name');
        }
      }
    }

    return found;
  }

  /// **What [file] declares loose and public**, outside a type: its functions,
  /// its getters and its variables, with where its name starts. Each line that
  /// starts in the first column and does not open a type, a directive or a
  /// comment is read: the name is the last one before the first `(`, `=` or
  /// `;`, without its generics. This way a return type that takes several
  /// lines, like a record, leaves the name at the start of its own.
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

  /// **The file of a view or of a dialog**, by its level:
  /// `task_list_view_project_detail.dart`, `text_dialog_shared.dart`. One of a
  /// sub-view or of a part, no.
  static final RegExp _viewFile = RegExp(
    r'^(?!.*_(?:sub|part)_view_)\w+_(?:view|dialog)_\w+\.dart$',
  );

  /// **The files of the views and of the dialogs.** A scope is recognized by
  /// its place, not by its name (F20): in the `container/` of the folder of a
  /// view it also carries `_view_`, and it is a scope. A normal barrel is not a
  /// view, and what its `container/` groups are several views.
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

  /// **Whether the loose function called at [start] returns pieces**, alone or
  /// inside something else, like a record with those of a layer (F17). What it
  /// returns says so, not its name.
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

  /// **Whether the scope [place] is only the type the view passes data to its
  /// sub-views with**: it declares no piece, and the file of the view uses it.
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

  /// **The view and the scope of a file of a sub-view**: the view is the
  /// closest folder that has the file of a view; the scope, the folder that
  /// hangs from it or, in its `container/`, the file itself. `null` if it is
  /// the file of a view, or if it does not belong to one.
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

  /// The public names of [file] that it paints or that are a piece: those of
  /// [publicNames], without its extensions, which are not used by their name,
  /// **and the loose functions that return pieces** inside something else, like
  /// a record with the widgets of a layer (case F17).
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

  /// **The chain of owners of a file**, from the closest to the first level:
  /// `[task_list, project_detail]` for a view of `project_detail`, `[message,
  /// shared]` for what belongs to a shared component, `[dates, home]` for a
  /// helper in `helpers/dates/` of the `home` layout, or `null` if the file
  /// belongs neither to a screen nor to `shared/`. **The domain folders count
  /// in any structure** (R39), not only in the views and the components.
  static List<String>? chainOf(String path) {
    final owners = ownersOf(path);
    final root = _ownersRootOf(path);
    if (owners == null || root == null) {
      return null;
    }
    // `<structure>/<domain>/…/<file>`: what is between the structure and the
    // file are its domains.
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
    // The owner does not name itself: a page's own logic lives in
    // `logic/<page>/`, and its name does not repeat the page.
    return [
      for (var i = 0; i < chain.length; i++)
        if (i == 0 || chain[i] != chain[i - 1]) chain[i],
    ];
  }

  /// **The owners of a screen**: the page and its layout, the screen alone, or
  /// `shared`.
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

  /// The folder of the owners of [path]: that of its page, that of its screen
  /// or `shared/`. What hangs from it are its structures.
  static String? _ownersRootOf(String path) => RegExp(
    r'^lib/interface/(?:shared/|layouts/\w+/pages/\w+/|(?:pages|layouts)/\w+/)',
  ).firstMatch(path)?.group(0);

  /// **The public names of a file**: its types, its `mixin`s, its extensions
  /// and the functions that return a piece. The others do something or work out
  /// a value, and are named as it is said in the language of the code (§6.4).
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

  /// The types that [file] declares, **with its `mixin`s**: a mixin is also a
  /// name that is inherited, and carries its order like a class.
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

  /// The Flutter families that are respected and how theirs end (Kitsune for
  /// Flutter, *The names the technology gives*). It is a closed list.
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

  /// The classes of [file] that are of a family, with its suffix.
  static Map<String, String> _familyOf(FileArchitecture file) => {
    for (final match in RegExp(
      r'class\s+(\w+)(?:<[^{]*?>)?\s+extends\s+(\w+)',
    ).allMatches(file.code))
      for (final MapEntry(:key, :value) in _families.entries)
        if (key.hasMatch(match.group(2)!)) match.group(1)!: value,
  };

  /// [name] without the suffix of its family: what the project names.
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

  /// An upward lookup of Flutter, with the type it looks for, if it says it.
  static final RegExp _lookup = RegExp(
    r'\b(?:(?:dependOn|get|getElementFor)InheritedWidgetOfExactType'
    r'|find(?:Root)?Ancestor(?:State|Widget|RenderObject)Of(?:Exact)?Type'
    r'|inheritFrom)\b'
    r'(?:\s*<\s*(?:\w+\.)?(\w+))?',
  );

  /// An extension: what it extends and its body.
  static final RegExp _extension = RegExp(
    r'^extension\s+(?:\w+\s*(?:<[^{]*?>)?\s+)?on\s+(\w+)[^{]*\{([\s\S]*?)^\}',
    multiLine: true,
  );

  /// What [code] names: `Class.method` and its `Class`, a loose function, and
  /// `extends Class` if it inherits it. **It does not matter what it is
  /// passed**: in a `builder`, the `context` has another name.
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

  /// The members that [code] uses: `context.showFailure(…)` and, inside an
  /// extension, also `showFailure(…)`.
  static Iterable<(String, int)> _membersUsed(String code) => [
    for (final match in RegExp(r'\.(\w+)\b').allMatches(code))
      (match.group(1)!, match.start),
    for (final body in _extension.allMatches(code))
      for (final match in RegExp(
        r'(?<![\w.])[a-z]\w*\b',
      ).allMatches(body.group(0)!))
        (match.group(0)!, body.start + match.start),
  ];

  /// The folder of the component of [path], or `null` if it belongs to none.
  static String? _componentOf(String path) =>
      RegExp(r'^.*/components/[^/]+/').stringMatch(path);

  /// **What a component cannot reach through the `context`**:
  ///
  /// - `readers`: the `of(context)` of the project, each one with its file
  ///   ([_contextReaders]), if they look up in it what a piece of the project
  ///   gives.
  /// - `members`: the members of the extensions that depend on the core, on a
  ///   package that acts outside or on a name of [foreign]. **Of any type a
  ///   component can have**: `BuildContext`, `String`…; those of a type of the
  ///   core or of a view do not, because none reaches it. The whole file of the
  ///   extension is measured, so one that may and another that may not go in
  ///   different files.
  ///
  /// **Both follow the chain to the end**: what uses another that already is
  /// one is one too, whether an `of` or a member. That is why they are counted
  /// together, and it repeats until no new one comes out.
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

    // What makes [code], of the class [owner], depend: what it looks up, an
    // `of` or a member that already depend.
    String? reason(String code, String path, {String? owner}) {
      for (final match in _lookup.allMatches(code)) {
        // What a Flutter widget gives does not belong to the project.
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

  /// What is private only exists in its file.
  static String _private(String name, String path) =>
      RegExp(r'(?:^|\s)_').hasMatch(name) ? '$path $name' : name;

  /// **What of [file] can read the `context` for another**, with the code that
  /// would say it:
  ///
  /// - a static method, a loose function or a constructor that receive a
  ///   `BuildContext`, as `Class.method`, `function` or `Class`;
  /// - a class that keeps it in a field, as `Class`;
  /// - what is inherited: a mixin, as `Mixin`, and a class, as `extends Class`.
  ///   Using a widget that reads its own is not inheriting it.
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
      // With its header: what it inherits also reads it.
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

  /// The body that starts at [start]: up to its `;` or, if it is a [block], up
  /// to the brace that closes it.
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

  /// The members of the extensions of [file] on a type a component can have:
  /// none of [unreachable].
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

  /// **The folder of [path], if a component cannot use what it keeps**, or
  /// `null`. What belongs to another component it can, whatever its folder is
  /// called.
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

  /// Whether [code] declares [name] as a field, a parameter or a variable of
  /// its own: then the name is its own, and not the one from outside.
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

  /// The superclass of each class of [file], if it says it.
  static Map<String, String> _parentsOf(FileArchitecture file) => {
    for (final match in RegExp(
      r'class\s+(\w+)(?:<[^{]*?>)?\s+extends\s+(\w+)',
    ).allMatches(file.code))
      match.group(1)!: match.group(2)!,
  };

  /// The superclasses of the state of a widget, of Flutter and of Riverpod.
  static const Set<String> _states = {'State', 'ConsumerState'};

  /// A level name as a segment, not inside another word: `_ImageView` yes,
  /// `_ViewportFrame` no.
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

  /// The door of a screen: its file, and in a layout, its pages.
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
