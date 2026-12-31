import '../../../core/constants/midi_constants.dart';
import '../../../shared/models/pad_definition.dart';

class SinglePadMapping {
  final int padIndex;
  final String padName;
  int midiNote; // 0..127
  String description;

  SinglePadMapping({
    required this.padIndex,
    required this.padName,
    required this.midiNote,
    this.description = "",
  });

  String get noteName => PadDefinition.noteNumberToName(midiNote);

  SinglePadMapping copyWith({
    int? padIndex,
    String? padName,
    int? midiNote,
    String? description,
  }) {
    return SinglePadMapping(
      padIndex: padIndex ?? this.padIndex,
      padName: padName ?? this.padName,
      midiNote: midiNote ?? this.midiNote,
      description: description ?? this.description,
    );
  }

  factory SinglePadMapping.fromJson(Map<String, dynamic> json) {
    return SinglePadMapping(
      padIndex: json['padIndex'] as int? ?? 0,
      padName: json['padName'] as String? ?? 'Pad',
      midiNote: json['midiNote'] as int? ?? 60,
      description: json['description'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'padIndex': padIndex,
      'padName': padName,
      'midiNote': midiNote,
      'description': description,
    };
  }
}

class MapModel {
  String name;
  String fileName;
  List<SinglePadMapping> mappings;

  MapModel({
    required this.name,
    this.fileName = "Config001.map",
    List<SinglePadMapping>? mappings,
  }) : mappings = mappings ?? [];

  static MapModel createDefault({String name = "Config001"}) {
    final list = <SinglePadMapping>[];
    for (int i = 0; i < 15; i++) {
      final def = PadDefinition.byIndex(i);
      final note = (i < MidiConstants.defaultPadNotes.length)
          ? MidiConstants.defaultPadNotes[i]
          : def.defaultMidiNote;
      list.add(SinglePadMapping(
        padIndex: i,
        padName: def.name,
        midiNote: note,
        description: def.description,
      ));
    }
    return MapModel(name: name, mappings: list);
  }

  MapModel copyWith({
    String? name,
    String? fileName,
    List<SinglePadMapping>? mappings,
  }) {
    return MapModel(
      name: name ?? this.name,
      fileName: fileName ?? this.fileName,
      mappings: mappings ?? this.mappings.map((m) => m.copyWith()).toList(),
    );
  }
}

