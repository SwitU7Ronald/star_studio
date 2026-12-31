import 'dart:convert';
import 'dart:typed_data';
import '../validators/model_validators.dart';
import '../../features/note_mapping/models/map_model.dart';
import '../../features/kit_editor/models/kit_model.dart';
import '../../features/sequencer/models/pattern_model.dart';
import '../../features/song_arranger/models/song_model.dart';

class FileCodec {
  // ==========================================
  // .MAP FILE (Key/Note Configuration)
  // Header: NMPH (16 bytes payload)
  //   [0..1]: Version / Signature (0x003D)
  //   [2..3]: Pad count (0x000F = 15)
  //   [4..7]: Reserved (0)
  //   [8..15]: Map Name (8 ASCII chars space-padded)
  // Data: NMP  (30 bytes payload = 15 x [pad_id, note])
  // ==========================================
  static Uint8List encodeMap(MapModel map) {
    final builder = BytesBuilder();

    // 1. Chunk: NMPH (Header)
    builder.add(ascii.encode("NMPH"));
    final headerLen = ByteData(4)..setUint32(0, 0x10, Endian.little);
    builder.add(headerLen.buffer.asUint8List());

    final hPayload = Uint8List(16);
    final bd = ByteData.sublistView(hPayload);
    bd.setUint16(0, 0x003D, Endian.little);
    bd.setUint16(2, 15, Endian.little);
    bd.setUint32(4, 0, Endian.little);

    final rawName = ascii.encode(map.name.padRight(8).substring(0, 8));
    for (int i = 0; i < 8; i++) {
      hPayload[8 + i] = rawName[i];
    }
    builder.add(hPayload);

    // 2. Chunk: NMP  (Data)
    builder.add(ascii.encode("NMP "));
    final dataLen = ByteData(4)..setUint32(0, 30, Endian.little);
    builder.add(dataLen.buffer.asUint8List());

    // 15 pairs of [pad_index, midi_note]
    for (int i = 0; i < 15; i++) {
      final mapping = map.mappings.firstWhere(
        (m) => m.padIndex == i,
        orElse: () => SinglePadMapping(padIndex: i, padName: "Pad ${i + 1}", midiNote: 60),
      );
      builder.addByte(mapping.padIndex & 0xFF);
      builder.addByte(mapping.midiNote & 0x7F);
    }

    return builder.toBytes();
  }

  static MapModel decodeMap(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const FormatException("The file is an empty file");
    }
    if (bytes.length < 58) {
      throw FormatException("Invalid .map file: File size too small (${bytes.length} bytes)");
    }

    final magic1 = ascii.decode(bytes.sublist(0, 4));
    if (magic1 != "NMPH") {
      throw FormatException("Invalid .map file magic header: expected 'NMPH', got '$magic1'");
    }

    final name = ascii.decode(bytes.sublist(16, 24)).trim();

    int nmpPos = -1;
    for (int i = 20; i < bytes.length - 4; i++) {
      if (bytes[i] == 0x4E && bytes[i + 1] == 0x4D && bytes[i + 2] == 0x50 && bytes[i + 3] == 0x20) {
        nmpPos = i;
        break;
      }
    }

    final mappings = <SinglePadMapping>[];
    if (nmpPos != -1 && nmpPos + 8 + 30 <= bytes.length) {
      final dataStart = nmpPos + 8;
      for (int i = 0; i < 15; i++) {
        final padIdx = bytes[dataStart + (i * 2)];
        final note = bytes[dataStart + (i * 2) + 1];
        mappings.add(SinglePadMapping(
          padIndex: padIdx,
          padName: "Pad ${padIdx + 1}",
          midiNote: note,
        ));
      }
    }

    return MapModel(
      name: name.isNotEmpty ? name : "Config001",
      mappings: mappings,
    );
  }

  // ==========================================
  // .KIT FILE (Drum Kit Configuration)
  // Header: KITH (16 bytes: Name, Master Volume)
  // Chunks: KITI (16 bytes each for 15 pads)
  // ==========================================
  static Uint8List encodeKit(KitModel kit) {
    final builder = BytesBuilder();

    // 1. Chunk: KITH (Kit Header)
    builder.add(ascii.encode("KITH"));
    final hLen = ByteData(4)..setUint32(0, 0x10, Endian.little);
    builder.add(hLen.buffer.asUint8List());

    final hPayload = Uint8List(16);
    final nameBytes = utf8.encode(kit.name);
    for (int i = 0; i < 12; i++) {
      if (i < nameBytes.length) {
        hPayload[i] = nameBytes[i];
      } else {
        hPayload[i] = 0x20;
      }
    }
    hPayload[12] = kit.masterVolume.clamp(0, 32);
    builder.add(hPayload);

    // 2. Chunks: KITI for each of the 15 pads
    for (int p = 0; p < 15; p++) {
      final pad = kit.pads.firstWhere(
        (pd) => pd.padIndex == p,
        orElse: () => PadKitConfig(padIndex: p, padName: "Pad ${p + 1}"),
      );

      final l1 = pad.layers[0];
      builder.add(ascii.encode("KITI"));
      final iLen = ByteData(4)..setUint32(0, 0x10, Endian.little);
      builder.add(iLen.buffer.asUint8List());

      final itemBytes = Uint8List(16);
      final bd = ByteData.sublistView(itemBytes);
      bd.setUint16(0, l1.voiceId, Endian.little);
      itemBytes[2] = l1.volume.clamp(0, 32);
      itemBytes[3] = (l1.pan + 8).clamp(0, 16);
      itemBytes[4] = l1.reverb.clamp(0, 32);
      itemBytes[5] = (l1.pitch + 12).clamp(0, 24);
      itemBytes[6] = l1.repeat ? 1 : 0;
      itemBytes[7] = l1.exclusiveGroup.clamp(0, 2);

      if (pad.layers.length > 1) {
        final l2 = pad.layers[1];
        bd.setUint16(8, l2.voiceId, Endian.little);
        itemBytes[10] = l2.volume.clamp(0, 32);
      }
      builder.add(itemBytes);
    }

    return builder.toBytes();
  }

  static KitModel decodeKit(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const FormatException("The file is an empty file");
    }
    if (bytes.length < 24) {
      throw FormatException("Invalid .kit file: length too short (${bytes.length} bytes)");
    }

    final magic = ascii.decode(bytes.sublist(0, 4));
    if (magic != "KITH") {
      throw FormatException("Expected 'KITH' header, got '$magic'");
    }

    final name = utf8.decode(bytes.sublist(8, 20)).trim();
    final masterVol = bytes.length > 20 ? bytes[20] : 30;

    final pads = <PadKitConfig>[];
    int offset = 24;

    for (int p = 0; p < 15; p++) {
      if (offset + 24 <= bytes.length) {
        final chunkMagic = ascii.decode(bytes.sublist(offset, offset + 4));
        if (chunkMagic == "KITI") {
          final payload = bytes.sublist(offset + 8, offset + 24);
          final bd = ByteData.sublistView(payload);
          final voiceId = bd.getUint16(0, Endian.little);
          final vol = payload[2];
          final pan = payload[3] - 8;
          final rev = payload[4];
          final pitch = (payload[5] - 12).clamp(-12, 12);
          final repeat = payload[6] == 1;
          final group = payload[7];

          pads.add(PadKitConfig(
            padIndex: p,
            padName: "Pad ${p + 1}",
            layers: [
              LayerConfig(
                layerIndex: 0,
                voiceId: voiceId,
                volume: vol,
                pan: pan,
                reverb: rev,
                pitch: pitch,
                repeat: repeat,
                exclusiveGroup: group,
              ),
              LayerConfig(layerIndex: 1, volume: 0),
              LayerConfig(layerIndex: 2, volume: 0),
            ],
          ));
        }
        offset += 24;
      }
    }

    return KitModel(
      id: 51,
      name: name.isNotEmpty ? name : "LoadedKit",
      masterVolume: masterVol,
      pads: pads,
    );
  }

  // ==========================================
  // .PTN FILE (Pattern / Sequencer Groove)
  // Header: PTSH (16 bytes: Pattern ID, BPM, TimeSig, Name)
  // Data:   PTSD (Events: 8 bytes per step note)
  // ==========================================
  static Uint8List encodePattern(PatternModel pattern) {
    final builder = BytesBuilder();

    // 1. Chunk: PTSH (Header)
    builder.add(ascii.encode("PTSH"));
    final hLen = ByteData(4)..setUint32(0, 0x10, Endian.little);
    builder.add(hLen.buffer.asUint8List());

    final hPayload = Uint8List(16);
    final bd = ByteData.sublistView(hPayload);
    bd.setUint16(0, pattern.id, Endian.little);
    bd.setUint16(2, pattern.tempo, Endian.little);
    hPayload[4] = pattern.numerator & 0xFF;
    hPayload[5] = pattern.denominator & 0xFF;

    final nameBytes = ascii.encode(pattern.name.padRight(8).substring(0, 8));
    for (int i = 0; i < 8; i++) {
      hPayload[8 + i] = nameBytes[i];
    }
    builder.add(hPayload);

    // 2. Chunk: PTSD (Data notes)
    final allNotes = <Map<String, dynamic>>[];
    for (final seg in pattern.segments) {
      for (final note in seg.notes) {
        allNotes.add({
          'seg': seg.segmentType.index,
          'pad': note.padIndex,
          'step': note.step,
          'tick': note.tick,
          'vel': note.velocity,
        });
      }
    }

    if (allNotes.length >= ModelValidators.maxPatternNotes) {
      throw const FormatException("The total number of notes in one pattern must be less than 300");
    }

    builder.add(ascii.encode("PTSD"));
    final dLen = ByteData(4)..setUint32(0, allNotes.length * 8, Endian.little);
    builder.add(dLen.buffer.asUint8List());

    for (final n in allNotes) {
      final nBytes = Uint8List(8);
      final nbd = ByteData.sublistView(nBytes);
      nBytes[0] = n['seg'] as int;
      nBytes[1] = n['pad'] as int;
      nBytes[2] = n['step'] as int;
      nBytes[3] = n['vel'] as int;
      nbd.setUint16(4, n['tick'] as int, Endian.little);
      builder.add(nBytes);
    }

    return builder.toBytes();
  }

  static PatternModel decodePattern(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const FormatException("The file is an empty file");
    }
    if (bytes.length < 24) {
      throw FormatException("Invalid .ptn file: size too small (${bytes.length} bytes)");
    }

    final magic = ascii.decode(bytes.sublist(0, 4));
    if (magic != "PTSH") {
      throw FormatException("Expected 'PTSH' header, got '$magic'");
    }

    final bd = ByteData.sublistView(bytes);
    final id = bd.getUint16(8, Endian.little);
    final bpm = bd.getUint16(10, Endian.little);
    final num = bytes[12];
    final den = bytes[13];
    final name = ascii.decode(bytes.sublist(16, 24)).trim();

    final model = PatternModel(
      id: id > 0 ? id : 51,
      name: name.isNotEmpty ? name : "Pattern051",
      tempo: bpm > 0 ? bpm : 120,
      numerator: num > 0 ? num : 4,
      denominator: den > 0 ? den : 4,
    );

    int ptsdPos = -1;
    for (int i = 20; i < bytes.length - 4; i++) {
      if (bytes[i] == 0x50 && bytes[i + 1] == 0x54 && bytes[i + 2] == 0x53 && bytes[i + 3] == 0x44) {
        ptsdPos = i;
        break;
      }
    }

    if (ptsdPos != -1 && ptsdPos + 8 <= bytes.length) {
      final dataLen = bd.getUint32(ptsdPos + 4, Endian.little);
      final eventCount = dataLen ~/ 8;
      final start = ptsdPos + 8;
      for (int i = 0; i < eventCount && (start + (i + 1) * 8) <= bytes.length; i++) {
        final offset = start + (i * 8);
        final segIdx = bytes[offset];
        final pad = bytes[offset + 1];
        final step = bytes[offset + 2];
        final vel = bytes[offset + 3];
        final tick = bd.getUint16(offset + 4, Endian.little);

        if (segIdx < model.segments.length) {
          model.segments[segIdx].notes.add(NoteEvent(
            padIndex: pad,
            step: step,
            tick: tick,
            velocity: vel,
          ));
        }
      }
    }

    return model;
  }

  // ==========================================
  // .SONG FILE (Arranged Song Steps)
  // Header: SNGH (16 bytes: Song ID, Step count, Name)
  // Data:   SNGL (4 bytes per step: Pattern, Type, Ticks, Repeat)
  // ==========================================
  static Uint8List encodeSong(SongModel song) {
    if (song.steps.length > ModelValidators.maxSongSteps) {
      throw const FormatException("The number of pattern must be less than or equal to 128");
    }
    final builder = BytesBuilder();

    // 1. Chunk: SNGH (Header)
    builder.add(ascii.encode("SNGH"));
    final hLen = ByteData(4)..setUint32(0, 0x10, Endian.little);
    builder.add(hLen.buffer.asUint8List());

    final hPayload = Uint8List(16);
    final bd = ByteData.sublistView(hPayload);
    bd.setUint16(0, song.id, Endian.little);
    bd.setUint16(2, song.steps.length, Endian.little);

    final nameBytes = ascii.encode(song.name.padRight(8).substring(0, 8));
    for (int i = 0; i < 8; i++) {
      hPayload[8 + i] = nameBytes[i];
    }
    builder.add(hPayload);

    // 2. Chunk: SNGL (Steps)
    builder.add(ascii.encode("SNGL"));
    final sLen = ByteData(4)..setUint32(0, song.steps.length * 4, Endian.little);
    builder.add(sLen.buffer.asUint8List());

    for (final s in song.steps) {
      builder.addByte(s.patternNo & 0xFF);
      builder.addByte(s.stepType.index & 0xFF);
      builder.addByte(s.repeatCount.clamp(1, 99) & 0xFF);
      builder.addByte((s.fillInsertTicks ~/ 4) & 0xFF);
    }

    return builder.toBytes();
  }

  static SongModel decodeSong(Uint8List bytes) {
    if (bytes.isEmpty) {
      throw const FormatException("The file is an empty file");
    }
    if (bytes.length < 24) {
      throw FormatException("Invalid .song file: size too small (${bytes.length} bytes)");
    }

    final magic = ascii.decode(bytes.sublist(0, 4));
    if (magic != "SNGH") {
      throw FormatException("Expected 'SNGH' header, got '$magic'");
    }

    final bd = ByteData.sublistView(bytes);
    final id = bd.getUint16(8, Endian.little);
    final name = ascii.decode(bytes.sublist(16, 24)).trim();

    final song = SongModel(
      id: id > 0 ? id : 1,
      name: name.isNotEmpty ? name : "Song001",
      steps: [],
    );

    int snglPos = -1;
    for (int i = 20; i < bytes.length - 4; i++) {
      if (bytes[i] == 0x53 && bytes[i + 1] == 0x4E && bytes[i + 2] == 0x47 && bytes[i + 3] == 0x4C) {
        snglPos = i;
        break;
      }
    }

    if (snglPos != -1 && snglPos + 8 <= bytes.length) {
      final sLen = bd.getUint32(snglPos + 4, Endian.little);
      final stepCount = sLen ~/ 4;
      final start = snglPos + 8;
      for (int i = 0; i < stepCount && (start + (i + 1) * 4) <= bytes.length; i++) {
        final offset = start + (i * 4);
        final ptn = bytes[offset];
        final typeIdx = bytes[offset + 1];
        final repeat = bytes[offset + 2];
        final ticks = bytes[offset + 3] * 4;

        final stepType = typeIdx < SongStepType.values.length
            ? SongStepType.values[typeIdx]
            : SongStepType.aMain;

        song.steps.add(SongStep(
          patternNo: ptn,
          stepType: stepType,
          repeatCount: repeat,
          fillInsertTicks: ticks,
        ));
      }
    }

    return song;
  }
}

