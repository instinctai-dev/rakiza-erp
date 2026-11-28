import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

String stampNow() {
  final d = DateTime.now();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}${two(d.month)}${two(d.day)}-${two(d.hour)}${two(d.minute)}';
}

Future<String?> pickSavePath(String name, String ext) async {
  final r = await FilePicker.platform.saveFile(dialogTitle: name, fileName: name, type: FileType.custom, allowedExtensions: [ext]);
  if (r == null) return null;
  return r.toLowerCase().endsWith('.$ext') ? r : '$r.$ext';
}

Future<String?> pickFile(String ext) async {
  final r = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: [ext]);
  return r?.files.single.path;
}

Future<String?> pickDir() => FilePicker.platform.getDirectoryPath();

void openFolder(String path) {
  try {
    if (Platform.isWindows) {
      Process.run('explorer', [p.normalize(path)]);
    } else if (Platform.isMacOS) {
      Process.run('open', [path]);
    } else {
      Process.run('xdg-open', [path]);
    }
  } catch (_) {}
}
