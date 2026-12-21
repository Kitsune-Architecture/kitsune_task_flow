import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Los archivos de las copias de seguridad. Lanza si el disco falla.
class BackupsFilesInfra {
  BackupsFilesInfra._();

  /// Instancia única.
  static final BackupsFilesInfra instance = BackupsFilesInfra._();

  Future<File> _file(String name) async => File(
    p.join((await getApplicationDocumentsDirectory()).path, 'backups', name),
  );

  /// Escribe una copia en un archivo nuevo, y devuelve su nombre.
  Future<String> write(int projectId, Map<String, Object?> content) async {
    final name = '$projectId-${DateTime.now().microsecondsSinceEpoch}.json';
    final file = await _file(name);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(content));
    return name;
  }

  /// Borra una copia, si está.
  Future<void> remove(String name) async {
    final file = await _file(name);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
