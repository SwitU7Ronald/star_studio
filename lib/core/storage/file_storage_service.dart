import 'dart:io';
import 'package:flutter/foundation.dart';

class FileStorageService {
  static final FileStorageService _instance = FileStorageService._internal();
  factory FileStorageService() => _instance;
  FileStorageService._internal();

  Future<void> saveFile({
    required String filePath,
    required Uint8List bytes,
  }) async {
    if (kIsWeb) {
      debugPrint("Web platform file save simulated: $filePath (${bytes.length} bytes)");
      return;
    }

    try {
      final file = File(filePath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes);
      debugPrint("Saved file to disk: $filePath (${bytes.length} bytes)");
    } catch (e) {
      debugPrint("FileStorageService saveFile error: $e");
      rethrow;
    }
  }

  Future<Uint8List?> readFile(String filePath) async {
    if (kIsWeb) {
      debugPrint("Web platform file read simulated: $filePath");
      return null;
    }

    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
      return null;
    } catch (e) {
      debugPrint("FileStorageService readFile error: $e");
      return null;
    }
  }

  Future<List<String>> listFiles(String directoryPath, {String extension = ''}) async {
    if (kIsWeb) return [];

    try {
      final dir = Directory(directoryPath);
      if (await dir.exists()) {
        final entities = await dir.list().toList();
        return entities
            .whereType<File>()
            .where((f) => extension.isEmpty || f.path.toLowerCase().endsWith(extension.toLowerCase()))
            .map((f) => f.path)
            .toList();
      }
      return [];
    } catch (e) {
      debugPrint("FileStorageService listFiles error: $e");
      return [];
    }
  }
}
