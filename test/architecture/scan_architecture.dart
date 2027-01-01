import 'dart:io';

/// **What the architecture tests read**: the production code as text, with its
/// imports already resolved.
///
/// These tests watch **who imports whom and where each file lives**, and that
/// is read in the text without understanding Dart: the analyzer is not needed.
///
/// **Generated files do not exist** for Kitsune: they neither count for
/// creating a `container/`, nor ask for a barrel, nor are checked. They are
/// discarded here, once.
abstract final class ScanArchitecture {
  /// The root of the production code. The tests measure `lib/`, not `test/`.
  static const String root = 'lib';

  /// The name of the package, to resolve its imports. **It is read from its
  /// `pubspec.yaml`**, not written here: this way these tests work as they are
  /// in any project.
  static final String package =
      'package:${RegExp(r'^name:\s*(\S+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)}/';

  /// **Every real file of `lib/`**, in a stable order: a failure always has to
  /// say the same list.
  static List<FileArchitecture> files() => [
    for (final entity in Directory(root).listSync(recursive: true))
      if (entity is File &&
          entity.path.endsWith('.dart') &&
          !isGenerated(entity.path))
        FileArchitecture(
          path: relative(entity.path),
          source: entity.readAsStringSync(),
        ),
  ]..sort((a, b) => a.path.compareTo(b.path));

  /// **The folders of `lib/`**, in a stable order.
  static List<DirectoryArchitecture> directories() => [
    for (final entity in Directory(root).listSync(recursive: true))
      if (entity is Directory) DirectoryArchitecture(relative(entity.path)),
  ]..sort((a, b) => a.path.compareTo(b.path));

  /// **The domain of each policy and of each data rule, by the folder where it
  /// is declared**, and not by the suffix of the name: an `enum` of codes or a
  /// type of the kernel do not always say it.
  static Map<String, String> rulesByDomain(List<FileArchitecture> files) => {
    for (final file in files)
      for (final root in const [
        'lib/core/rules/policies/',
        'lib/core/rules/data/',
      ])
        if (file.path.startsWith(root) &&
            file.path.substring(root.length).contains('/'))
          for (final name in file.declaredTypes)
            name: file.path.substring(root.length).split('/').first,
  };

  /// Whether a tool wrote it.
  static bool isGenerated(String path) =>
      path.endsWith('.g.dart') || path.endsWith('.freezed.dart');

  /// The path with forward slashes and from the root of the package.
  static String relative(String raw) =>
      raw.replaceAll(r'\', '/').replaceFirst(RegExp('^[./]*'), '');

  /// The line of [offset] in [text], counting from 1.
  static int lineAt(String text, int offset) =>
      '\n'.allMatches(text.substring(0, offset)).length + 1;
}

/// A production file, with the little the rules need to know about it.
class FileArchitecture {
  /// Constructor.
  FileArchitecture({required this.path, required this.source});

  /// Path from the root of the package, with forward slashes (`lib/core/...`).
  final String path;

  /// The whole text.
  final String source;

  /// **The text without comments.** The rules that look for code look at this,
  /// and not at [source]: the comments name classes and rules on purpose, to
  /// explain, and a rule that read them would find faults where there is only
  /// an explanation. Only spaces before the comment are removed, never a line
  /// break, so that the line a rule says is the one of the code.
  late final String code = source
      .replaceAll(RegExp(r'^[ \t]*///.*$', multiLine: true), '')
      .replaceAll(RegExp(r'^[ \t]*//.*$', multiLine: true), '');

  /// The layer: `core`, `interface` or `configs`.
  String get layer => path.split('/')[1];

  /// The folder that contains the file, without the final slash.
  String get folder => path.substring(0, path.lastIndexOf('/'));

  /// **What it imports from its own package**, resolved to paths of `lib/`.
  ///
  /// A relative import and a package one point to the same place and have to
  /// compare equal. **The `export`s do not go in**: re-exporting is the work of
  /// a barrel, and a domain rule that counted them would say that the barrel of
  /// `data/` depends on all the domains it exposes.
  late final List<String> ownImports = [
    for (final raw in _raw(
      RegExp('''^\\s*import\\s+['"]([^'"]+)['"]''', multiLine: true),
    ))
      ?resolve(raw),
  ];

  /// **Everything it reaches of the package**: what it imports and what it
  /// re-exports. It is what the layer rules look at: a layer does not reach
  /// another either by importing it or by re-exporting it.
  late final List<String> ownReferences = [
    for (final raw in _raw(
      RegExp(
        '''^\\s*(?:import|export|part)\\s+['"]([^'"]+)['"]''',
        multiLine: true,
      ),
    ))
      ?resolve(raw),
  ];

  /// **What it re-exports from its own package**: what it lets out of its
  /// container.
  late final List<String> ownExports = [
    for (final raw in _raw(
      RegExp('''^\\s*export\\s+['"]([^'"]+)['"]''', multiLine: true),
    ))
      ?resolve(raw),
  ];

  /// **The imports from outside the package**, just as they are.
  late final List<String> foreignImports = [
    for (final raw in _raw(
      RegExp('''^\\s*(?:import|export)\\s+['"]([^'"]+)['"]''', multiLine: true),
    ))
      if (raw.startsWith('package:') &&
          !raw.startsWith(ScanArchitecture.package))
        raw,
  ];

  /// **The imports, with their line**, just as they are written.
  late final List<(int, String)> importLines = [
    for (final match in RegExp(
      '''^\\s*import\\s+['"]([^'"]+)['"]''',
      multiLine: true,
    ).allMatches(source))
      (ScanArchitecture.lineAt(source, match.start), match.group(1)!),
  ];

  /// **The classes it declares.** It is needed so as not to confuse declaring
  /// with using: the constructor of a service use lives in its own file.
  late final Set<String> declaredClasses = {
    for (final match in RegExp(
      r'^\s*(?:abstract\s+|final\s+|sealed\s+|base\s+|interface\s+|mixin\s+)*class\s+(\w+)',
      multiLine: true,
    ).allMatches(code))
      match.group(1)!,
  };

  /// The classes **and the enums, typedefs and extension types** it declares: a
  /// data rule can be any of them.
  late final Set<String> declaredTypes = {
    ...declaredClasses,
    for (final match in RegExp(
      r'^\s*(?:enum|typedef|extension\s+type)\s+(\w+)',
      multiLine: true,
    ).allMatches(code))
      match.group(1)!,
  };

  /// **The public top-level names**: the types, the extensions, the functions
  /// and the variables. A barrel gives all those of its container, so what a
  /// file reaches is looked at by the names it uses.
  late final Set<String> topLevelNames = {
    for (final name in declaredTypes)
      if (!name.startsWith('_')) name,
    for (final match in RegExp(
      r'^(?:(?:base\s+)?(?:extension|mixin)\s+(?!type\b|class\b|on\b)([A-Za-z]\w*)'
      r'|(?:final|const|late|var)\s+(?:[\w<>?, ]+\s+)?([A-Za-z]\w*)\s*='
      r'|(?!import|export|part|library|class|enum|typedef|extension|mixin)'
      r'[A-Za-z_][\w<>?, ]*\s+(?:get\s+)?([A-Za-z]\w*)\s*(?:<[^(]*>)?(?:\(|=>))',
      multiLine: true,
    ).allMatches(code))
      (match.group(1) ?? match.group(2) ?? match.group(3))!,
  };

  /// **The code without what its strings say**, except what they interpolate: a
  /// word in a text is not a name. Each line stays in its place.
  late final String codeWithoutText = _CodeReader(source).read();

  /// Takes an import of the own package to its path from the root, or `null` if
  /// it is from another package or from `dart:`.
  String? resolve(String raw) {
    if (raw.startsWith(ScanArchitecture.package)) {
      return 'lib/${raw.substring(ScanArchitecture.package.length)}';
    }
    if (raw.contains(':')) {
      return null;
    }
    final parts = folder.split('/');
    for (final piece in raw.split('/')) {
      if (piece == '..') {
        parts.removeLast();
      } else if (piece != '.') {
        parts.add(piece);
      }
    }
    return parts.join('/');
  }

  Iterable<String> _raw(RegExp pattern) =>
      pattern.allMatches(source).map((match) => match.group(1)!);
}

/// **Reads a file and removes what is not code**: the comments and what the
/// strings say. **What a string interpolates is code**, and it can have another
/// string inside (`'${a(map['x'])}'`): that is why it is walked counting the
/// braces, and not with a regular expression. Each line stays in its place.
class _CodeReader {
  _CodeReader(this._source);

  final String _source;
  final StringBuffer _out = StringBuffer();
  int _at = 0;

  /// A string that interpolates nothing: `r'…'`.
  static final RegExp _raw = RegExp('r[\'"]');
  static final RegExp _word = RegExp(r'\w');
  static final RegExp _name = RegExp(r'[A-Za-z_]\w*');

  /// The code, without comments or texts.
  String read() {
    _code(interpolated: false);
    return _out.toString();
  }

  bool get _open => _at < _source.length;

  bool _sees(String text) => _source.startsWith(text, _at);

  /// The code, to the end or, inside a string, up to the brace that closes the
  /// interpolation.
  void _code({required bool interpolated}) {
    var depth = 0;
    while (_open) {
      final char = _source[_at];
      if (interpolated && depth == 0 && char == '}') {
        return;
      }
      if (_sees('//')) {
        while (_open && _source[_at] != '\n') {
          _at++;
        }
      } else if (_sees('/*')) {
        final end = _source.indexOf('*/', _at + 2);
        _skip(end < 0 ? _source.length : end + 2);
      } else if (char == "'" || char == '"') {
        _text(raw: false);
      } else if (_raw.matchAsPrefix(_source, _at) != null && !_inName) {
        _at++;
        _text(raw: true);
      } else {
        if (char == '{') {
          depth++;
        } else if (char == '}') {
          depth--;
        }
        _out.write(char);
        _at++;
      }
    }
  }

  /// Whether what comes before belongs to a name: in `for'…'`, the `r` does not
  /// belong to the string.
  bool get _inName => _at > 0 && _word.hasMatch(_source[_at - 1]);

  /// The string that starts here: only what it interpolates is left of it.
  void _text({required bool raw}) {
    final quote = _sees(_source[_at] * 3) ? _source[_at] * 3 : _source[_at];
    _at += quote.length;
    while (_open && !_sees(quote)) {
      if (!raw && _sees(r'\')) {
        _skip(_at + 2);
      } else if (!raw && _sees(r'${')) {
        _at += 2;
        _out.write(' ');
        _code(interpolated: true);
        _out.write(' ');
        _at++;
      } else if (!raw && _sees(r'$')) {
        final name = _name.matchAsPrefix(_source, _at + 1);
        _out.write(' ${name?.group(0) ?? ''} ');
        _at = name?.end ?? _at + 1;
      } else {
        _skip(_at + 1);
      }
    }
    _at += quote.length;
  }

  /// Skips to [end], and leaves the line breaks there are in between.
  void _skip(int end) {
    for (; _open && _at < end; _at++) {
      if (_source[_at] == '\n') {
        _out.write('\n');
      }
    }
  }
}

/// A production folder.
class DirectoryArchitecture {
  /// Constructor.
  DirectoryArchitecture(this.path);

  /// Path from the root of the package (`lib/core/rules/data/projects`).
  final String path;

  /// The name of the folder.
  String get name => path.split('/').last;

  /// Whether it is Kitsune's generic container.
  bool get isGeneric => name == 'container';

  /// **The real files that hang from it**, without going into its folders.
  late final List<String> ownFiles = [
    for (final entity in Directory(path).listSync())
      if (entity is File &&
          entity.path.endsWith('.dart') &&
          !ScanArchitecture.isGenerated(entity.path))
        ScanArchitecture.relative(entity.path).split('/').last,
  ]..sort();

  /// The folders that hang from it.
  late final List<String> ownDirectories = [
    for (final entity in Directory(path).listSync())
      if (entity is Directory)
        ScanArchitecture.relative(entity.path).split('/').last,
  ]..sort();
}
