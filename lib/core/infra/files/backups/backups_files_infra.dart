import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// The files of the backups. It throws if the disk fails.
class BackupsFilesInfra {
  BackupsFilesInfra._();

  /// Single instance.
  static final BackupsFilesInfra instance = BackupsFilesInfra._();

  Future<File> _file(String name) async => File(
    p.join((await getApplicationDocumentsDirectory()).path, 'backups', name),
  );

  /// Writes a backup to a new file, and returns its name.
  Future<String> write(int projectId, Map<String, Object?> content) async {
    final name = '$projectId-${DateTime.now().microsecondsSinceEpoch}.json';
    final file = await _file(name);
    await file.parent.create(recursive: true);
    await file.writeAsString(jsonEncode(content));
    return name;
  }

  /// Deletes a backup, if it is there.
  Future<void> remove(String name) async {
    final file = await _file(name);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
