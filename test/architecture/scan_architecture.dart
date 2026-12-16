import 'dart:io';

/// **Lo que leen las pruebas de arquitectura**: el código de producción como
/// texto, con sus importaciones ya resueltas.
///
/// Estas pruebas vigilan **quién importa a quién y dónde vive cada archivo**, y
/// eso se lee en el texto sin entender Dart: no hace falta el analizador.
///
/// **Los archivos generados no existen** para Kitsune: ni cuentan para crear un
/// `container/`, ni piden barril, ni se revisan. Se descartan aquí, una vez.
abstract final class ScanArchitecture {
  /// La raíz del código de producción. Las pruebas miden `lib/`, no `test/`.
  static const String root = 'lib';

  /// El nombre del paquete, para resolver sus importaciones. **Se lee de su
  /// `pubspec.yaml`**, no se escribe aquí: así estas pruebas sirven tal cual en
  /// cualquier proyecto.
  static final String package =
      'package:${RegExp(r'^name:\s*(\S+)', multiLine: true).firstMatch(File('pubspec.yaml').readAsStringSync())!.group(1)}/';

  /// **Todos los archivos reales de `lib/`**, en un orden estable: un fallo
  /// tiene que decir siempre la misma lista.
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

  /// **Las carpetas de `lib/`**, en un orden estable.
  static List<DirectoryArchitecture> directories() => [
    for (final entity in Directory(root).listSync(recursive: true))
      if (entity is Directory) DirectoryArchitecture(relative(entity.path)),
  ]..sort((a, b) => a.path.compareTo(b.path));

  /// **El dominio de cada policy y de cada data rule, por la carpeta donde se
  /// declara**, y no por el sufijo del nombre: un `enum` de códigos o un tipo
  /// del kernel no siempre lo dicen.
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

  /// Si lo escribió una herramienta.
  static bool isGenerated(String path) =>
      path.endsWith('.g.dart') || path.endsWith('.freezed.dart');

  /// La ruta con barras normales y desde la raíz del paquete.
  static String relative(String raw) =>
      raw.replaceAll(r'\', '/').replaceFirst(RegExp('^[./]*'), '');

  /// La línea de [offset] en [text], contando desde 1.
  static int lineAt(String text, int offset) =>
      '\n'.allMatches(text.substring(0, offset)).length + 1;
}

/// Un archivo de producción, con lo poco que las reglas necesitan saber de él.
class FileArchitecture {
  /// Constructor.
  FileArchitecture({required this.path, required this.source});

  /// Ruta desde la raíz del paquete, con barras normales (`lib/core/...`).
  final String path;

  /// El texto entero.
  final String source;

  /// **El texto sin comentarios.** Las reglas que buscan código miran esto, y
  /// no [source]: los comentarios nombran clases y reglas a propósito, para
  /// explicar, y una regla que los leyera encontraría faltas donde solo hay una
  /// explicación. Solo se quitan espacios antes del comentario, nunca un salto
  /// de línea, para que la línea que dice una regla sea la del código.
  late final String code = source
      .replaceAll(RegExp(r'^[ \t]*///.*$', multiLine: true), '')
      .replaceAll(RegExp(r'^[ \t]*//.*$', multiLine: true), '');

  /// La capa: `core`, `interface` o `configs`.
  String get layer => path.split('/')[1];

  /// La carpeta que contiene el archivo, sin la barra final.
  String get folder => path.substring(0, path.lastIndexOf('/'));

  /// **Si es una parte de un service** (§5.2): su nombre lleva `part` delante
  /// de la cadena de su dominio (`trash_part_projects_service_use.dart`).
  bool get isServicePart {
    const services = 'lib/core/uses/services/';
    if (!path.startsWith(services)) {
      return false;
    }
    final domains = path.substring(services.length).split('/')..removeLast();
    final chain = domains.reversed.where((folder) => folder != 'container');
    return path.endsWith('_part_${chain.join('_')}_service_use.dart');
  }

  /// **Lo que importa del propio paquete**, resuelto a rutas de `lib/`.
  ///
  /// Una importación relativa y una de paquete apuntan al mismo sitio y tienen
  /// que compararse iguales. **Los `export` no entran**: re-exportar es el
  /// trabajo de un barril, y una regla de dominio que los contara diría que el
  /// barril de `data/` depende de todos los dominios que expone.
  late final List<String> ownImports = [
    for (final raw in _raw(
      RegExp('''^\\s*import\\s+['"]([^'"]+)['"]''', multiLine: true),
    ))
      ?resolve(raw),
  ];

  /// **Todo lo que alcanza del paquete**: lo que importa y lo que re-exporta.
  /// Es lo que miran las reglas de capa: una capa no alcanza otra ni
  /// importándola ni re-exportándola.
  late final List<String> ownReferences = [
    for (final raw in _raw(
      RegExp(
        '''^\\s*(?:import|export|part)\\s+['"]([^'"]+)['"]''',
        multiLine: true,
      ),
    ))
      ?resolve(raw),
  ];

  /// **Lo que re-exporta del propio paquete**: lo que deja salir de su
  /// contenedor.
  late final List<String> ownExports = [
    for (final raw in _raw(
      RegExp('''^\\s*export\\s+['"]([^'"]+)['"]''', multiLine: true),
    ))
      ?resolve(raw),
  ];

  /// **Las importaciones de fuera del paquete**, tal como están.
  late final List<String> foreignImports = [
    for (final raw in _raw(
      RegExp('''^\\s*(?:import|export)\\s+['"]([^'"]+)['"]''', multiLine: true),
    ))
      if (raw.startsWith('package:') &&
          !raw.startsWith(ScanArchitecture.package))
        raw,
  ];

  /// **Las importaciones, con su línea**, tal como están escritas.
  late final List<(int, String)> importLines = [
    for (final match in RegExp(
      '''^\\s*import\\s+['"]([^'"]+)['"]''',
      multiLine: true,
    ).allMatches(source))
      (ScanArchitecture.lineAt(source, match.start), match.group(1)!),
  ];

  /// **Las clases que declara.** Hace falta para no confundir declarar con
  /// usar: el constructor de un service use vive en su propio archivo.
  late final Set<String> declaredClasses = {
    for (final match in RegExp(
      r'^\s*(?:abstract\s+|final\s+|sealed\s+|base\s+|interface\s+|mixin\s+)*class\s+(\w+)',
      multiLine: true,
    ).allMatches(code))
      match.group(1)!,
  };

  /// Las clases **y los enums, typedefs y extension types** que declara: un
  /// data rule puede ser cualquiera de ellos.
  late final Set<String> declaredTypes = {
    ...declaredClasses,
    for (final match in RegExp(
      r'^\s*(?:enum|typedef|extension\s+type)\s+(\w+)',
      multiLine: true,
    ).allMatches(code))
      match.group(1)!,
  };

  /// **Los nombres públicos de primer nivel**: los tipos, las extensiones, las
  /// funciones y las variables. Un barril da todos los de su contenedor, así
  /// que lo que un archivo alcanza se mira por los nombres que usa.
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

  /// **El código sin lo que dicen sus cadenas**, salvo lo que interpolan: una
  /// palabra en un texto no es un nombre. Cada línea sigue en su sitio.
  late final String codeWithoutText = _CodeReader(source).read();

  /// Lleva una importación del propio paquete a su ruta desde la raíz, o
  /// `null` si es de otro paquete o de `dart:`.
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

/// **Lee un archivo y quita lo que no es código**: los comentarios y lo que
/// dicen las cadenas. **Lo que una cadena interpola sí es código**, y puede
/// llevar otra cadena dentro (`'${a(map['x'])}'`): por eso se recorre contando
/// las llaves, y no con una expresión regular. Cada línea sigue en su sitio.
class _CodeReader {
  _CodeReader(this._source);

  final String _source;
  final StringBuffer _out = StringBuffer();
  int _at = 0;

  /// Una cadena que no interpola nada: `r'…'`.
  static final RegExp _raw = RegExp('r[\'"]');
  static final RegExp _word = RegExp(r'\w');
  static final RegExp _name = RegExp(r'[A-Za-z_]\w*');

  /// El código, sin comentarios ni textos.
  String read() {
    _code(interpolated: false);
    return _out.toString();
  }

  bool get _open => _at < _source.length;

  bool _sees(String text) => _source.startsWith(text, _at);

  /// El código, hasta el final o, dentro de una cadena, hasta la llave que
  /// cierra la interpolación.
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

  /// Si lo de antes es de un nombre: en `for'…'`, la `r` no es de la cadena.
  bool get _inName => _at > 0 && _word.hasMatch(_source[_at - 1]);

  /// La cadena que empieza aquí: de ella solo queda lo que interpola.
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

  /// Salta hasta [end], y deja los saltos de línea que haya en medio.
  void _skip(int end) {
    for (; _open && _at < end; _at++) {
      if (_source[_at] == '\n') {
        _out.write('\n');
      }
    }
  }
}

/// Una carpeta de producción.
class DirectoryArchitecture {
  /// Constructor.
  DirectoryArchitecture(this.path);

  /// Ruta desde la raíz del paquete (`lib/core/rules/data/projects`).
  final String path;

  /// El nombre de la carpeta.
  String get name => path.split('/').last;

  /// Si es el contenedor Genérico de Kitsune.
  bool get isGeneric => name == 'container';

  /// **Los archivos reales que cuelgan de ella**, sin entrar en sus carpetas.
  late final List<String> ownFiles = [
    for (final entity in Directory(path).listSync())
      if (entity is File &&
          entity.path.endsWith('.dart') &&
          !ScanArchitecture.isGenerated(entity.path))
        ScanArchitecture.relative(entity.path).split('/').last,
  ]..sort();

  /// Las carpetas que cuelgan de ella.
  late final List<String> ownDirectories = [
    for (final entity in Directory(path).listSync())
      if (entity is Directory)
        ScanArchitecture.relative(entity.path).split('/').last,
  ]..sort();
}
