import 'dart:typed_data';
import '../../../core/protocol/file_codec.dart';
import '../../../core/storage/file_storage_service.dart';
import '../models/song_model.dart';

abstract class ISongRepository {
  Future<SongModel> loadSong(int slot, {String? filePath});
  Future<void> saveSong(SongModel song, {String directoryPath});
  Uint8List exportSongBytes(SongModel song);
  SongModel importSongBytes(Uint8List bytes);
}

class SongRepository implements ISongRepository {
  final FileStorageService _storage;

  SongRepository({FileStorageService? storage})
      : _storage = storage ?? FileStorageService();

  @override
  Future<SongModel> loadSong(int slot, {String? filePath}) async {
    final fileName = "Song${slot.toString().padLeft(3, '0')}.song";
    final path = filePath ?? "Upload/Song/$fileName";
    final bytes = await _storage.readFile(path);
    if (bytes != null && bytes.isNotEmpty) {
      return FileCodec.decodeSong(bytes);
    }
    return SongModel.createDefault(id: slot, name: "Song${slot.toString().padLeft(3, '0')}");
  }

  @override
  Future<void> saveSong(SongModel song, {String directoryPath = "Upload/Song"}) async {
    final fileName = "Song${song.id.toString().padLeft(3, '0')}.song";
    final fullPath = "$directoryPath/$fileName";
    final bytes = FileCodec.encodeSong(song);
    await _storage.saveFile(filePath: fullPath, bytes: bytes);
  }

  @override
  Uint8List exportSongBytes(SongModel song) {
    return FileCodec.encodeSong(song);
  }

  @override
  SongModel importSongBytes(Uint8List bytes) {
    return FileCodec.decodeSong(bytes);
  }
}

