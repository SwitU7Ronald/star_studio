import 'dart:typed_data';
import '../../../core/protocol/file_codec.dart';
import '../../../core/storage/file_storage_service.dart';
import '../models/pattern_model.dart';

abstract class ISequencerRepository {
  Future<PatternModel> loadPattern(int slot, {String? filePath});
  Future<void> savePattern(PatternModel pattern, {String directoryPath});
  Uint8List exportPatternBytes(PatternModel pattern);
  PatternModel importPatternBytes(Uint8List bytes);
}

class SequencerRepository implements ISequencerRepository {
  final FileStorageService _storage;

  SequencerRepository({FileStorageService? storage})
      : _storage = storage ?? FileStorageService();

  @override
  Future<PatternModel> loadPattern(int slot, {String? filePath}) async {
    final fileName = "Ptn${slot.toString().padLeft(3, '0')}.ptn";
    final path = filePath ?? "Upload/Ptn/$fileName";
    final bytes = await _storage.readFile(path);
    if (bytes != null && bytes.isNotEmpty) {
      return FileCodec.decodePattern(bytes);
    }
    return PatternModel.createDefault(id: slot, name: "Ptn${slot.toString().padLeft(3, '0')}");
  }

  @override
  Future<void> savePattern(PatternModel pattern, {String directoryPath = "Upload/Ptn"}) async {
    final fileName = "Ptn${pattern.id.toString().padLeft(3, '0')}.ptn";
    final fullPath = "$directoryPath/$fileName";
    final bytes = FileCodec.encodePattern(pattern);
    await _storage.saveFile(filePath: fullPath, bytes: bytes);
  }

  @override
  Uint8List exportPatternBytes(PatternModel pattern) {
    return FileCodec.encodePattern(pattern);
  }

  @override
  PatternModel importPatternBytes(Uint8List bytes) {
    return FileCodec.decodePattern(bytes);
  }
}

