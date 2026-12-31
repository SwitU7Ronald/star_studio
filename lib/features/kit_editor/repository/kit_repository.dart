import 'dart:typed_data';
import '../../../core/protocol/file_codec.dart';
import '../../../core/storage/file_storage_service.dart';
import '../models/kit_model.dart';

abstract class IKitRepository {
  Future<KitModel> loadKit(int slot, {String? customPath});
  Future<void> saveKit(KitModel kit, {String directoryPath});
  Uint8List exportKitBytes(KitModel kit);
  KitModel importKitBytes(Uint8List bytes);
}

class KitRepository implements IKitRepository {
  final FileStorageService _storage;

  KitRepository({FileStorageService? storage})
      : _storage = storage ?? FileStorageService();

  @override
  Future<KitModel> loadKit(int slot, {String? customPath}) async {
    final fileName = "Kit${slot.toString().padLeft(3, '0')}.kit";
    final path = customPath ?? "Upload/Kit/$fileName";

    final bytes = await _storage.readFile(path);
    if (bytes != null && bytes.isNotEmpty) {
      return FileCodec.decodeKit(bytes);
    }

    // Default User Kit if no local binary file exists on disk
    return KitModel.createDefault(id: slot, name: "UserKit${slot.toString().padLeft(3, '0')}");
  }

  @override
  Future<void> saveKit(KitModel kit, {String directoryPath = "Upload/Kit"}) async {
    final fileName = "Kit${kit.id.toString().padLeft(3, '0')}.kit";
    final fullPath = "$directoryPath/$fileName";
    final bytes = FileCodec.encodeKit(kit);
    await _storage.saveFile(filePath: fullPath, bytes: bytes);
  }

  @override
  Uint8List exportKitBytes(KitModel kit) {
    return FileCodec.encodeKit(kit);
  }

  @override
  KitModel importKitBytes(Uint8List bytes) {
    return FileCodec.decodeKit(bytes);
  }
}

