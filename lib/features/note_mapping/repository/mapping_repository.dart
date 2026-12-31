import 'dart:typed_data';
import '../../../core/protocol/file_codec.dart';
import '../../../core/storage/file_storage_service.dart';
import '../models/map_model.dart';

abstract class IMappingRepository {
  Future<MapModel> loadMap({String? filePath});
  Future<void> saveMap(MapModel map, {String directoryPath});
  Uint8List exportMapBytes(MapModel map);
  MapModel importMapBytes(Uint8List bytes);
}

class MappingRepository implements IMappingRepository {
  final FileStorageService _storage;

  MappingRepository({FileStorageService? storage})
      : _storage = storage ?? FileStorageService();

  @override
  Future<MapModel> loadMap({String? filePath}) async {
    final path = filePath ?? "Upload/Map/Config001.map";
    final bytes = await _storage.readFile(path);
    if (bytes != null && bytes.isNotEmpty) {
      return FileCodec.decodeMap(bytes);
    }
    return MapModel.createDefault();
  }

  @override
  Future<void> saveMap(MapModel map, {String directoryPath = "Upload/Map"}) async {
    final fullPath = "$directoryPath/${map.fileName}";
    final bytes = FileCodec.encodeMap(map);
    await _storage.saveFile(filePath: fullPath, bytes: bytes);
  }

  @override
  Uint8List exportMapBytes(MapModel map) {
    return FileCodec.encodeMap(map);
  }

  @override
  MapModel importMapBytes(Uint8List bytes) {
    return FileCodec.decodeMap(bytes);
  }
}

