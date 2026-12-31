// ignore_for_file: avoid_print
import 'dart:io';
import 'package:rockstar_pad20_pro_advanced/core/protocol/file_codec.dart';
import 'package:rockstar_pad20_pro_advanced/features/sequencer/models/pattern_model.dart';
import 'package:rockstar_pad20_pro_advanced/features/song_arranger/models/song_model.dart';

void main() {
  final ptn = PatternModel.createDefault(id: 51, name: 'Garba112');
  final ptnBytes = FileCodec.encodePattern(ptn);
  File('C:/Users/Kshitij Parmar/.gemini/antigravity/brain/5aaa2f9c-ac5b-4690-ab1f-59dbade4ece5/scratch/sample.ptn').writeAsBytesSync(ptnBytes);

  final song = SongModel.createDefault(id: 1, name: 'Song001');
  final songBytes = FileCodec.encodeSong(song);
  File('C:/Users/Kshitij Parmar/.gemini/antigravity/brain/5aaa2f9c-ac5b-4690-ab1f-59dbade4ece5/scratch/sample.song').writeAsBytesSync(songBytes);
  print('Generated sample.ptn (${ptnBytes.length} bytes) and sample.song (${songBytes.length} bytes)');
}

