import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Keeps the chosen language in a small file, separate from the scan database
/// so that it can be read before the first screen is shown.
class LanguageStorage {
  const LanguageStorage();

  Future<File> _file() async {
    final directory = await getApplicationSupportDirectory();
    return File(p.join(directory.path, 'language.txt'));
  }

  Future<String?> read() async {
    final file = await _file();
    return await file.exists() ? (await file.readAsString()).trim() : null;
  }

  Future<void> write(String code) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    await file.writeAsString(code, flush: true);
  }
}
