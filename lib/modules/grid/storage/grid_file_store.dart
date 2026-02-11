import 'dart:io';
import 'dart:typed_data';


class GridFileStore {
  GridFileStore({required Future<String> Function() pathProvider}) : _pathProvider = pathProvider;

  final Future<String> Function() _pathProvider;

  Future<File> get _file async {
    final path = await _pathProvider();
    return File(path);
  }

  Future<Uint8List?> readBytes() async {
    final file = await _file;
    if (!await file.exists()) {
      return null;
    }
    return await file.readAsBytes();
  }

  Future<void> writeBytes(Uint8List bytes) async {
    final file = await _file;
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
  }

  Future<void> deleteFile() async {
    final file = await _file;
    if (await file.exists()) {
      await file.delete();
    }
  }
}
