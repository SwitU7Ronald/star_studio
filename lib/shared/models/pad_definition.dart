class PadDefinition {
  final int index;
  final String name;
  final String shortLabel;
  final String description;
  final int defaultMidiNote;
  final bool isMainPad;
  final bool isExternal;
  final bool isPedal;

  const PadDefinition({
    required this.index,
    required this.name,
    required this.shortLabel,
    required this.description,
    required this.defaultMidiNote,
    this.isMainPad = false,
    this.isExternal = false,
    this.isPedal = false,
  });

  // Exactly 15 Zones for Rockstar PAD20 PRO ADVANCED
  static const List<PadDefinition> allPads = [
    PadDefinition(index: 0, name: "Pad 1", shortLabel: "PAD 1", description: "Main Surface Pad 1", defaultMidiNote: 49, isMainPad: true),
    PadDefinition(index: 1, name: "Pad 2", shortLabel: "PAD 2", description: "Main Surface Pad 2", defaultMidiNote: 48, isMainPad: true),
    PadDefinition(index: 2, name: "Pad 3", shortLabel: "PAD 3", description: "Main Surface Pad 3", defaultMidiNote: 45, isMainPad: true),
    PadDefinition(index: 3, name: "Pad 4", shortLabel: "PAD 4", description: "Main Surface Pad 4", defaultMidiNote: 51, isMainPad: true),
    PadDefinition(index: 4, name: "Pad 5", shortLabel: "PAD 5", description: "Main Surface Pad 5 (Kick)", defaultMidiNote: 36, isMainPad: true),
    PadDefinition(index: 5, name: "Pad 6", shortLabel: "PAD 6", description: "Main Surface Pad 6 (Snare)", defaultMidiNote: 38, isMainPad: true),
    PadDefinition(index: 6, name: "Pad 7 HH CL", shortLabel: "PAD 7 (CL)", description: "Closed Hi-Hat Pad", defaultMidiNote: 42, isMainPad: true),
    PadDefinition(index: 7, name: "Pad 8 HH OP", shortLabel: "PAD 8 (OP)", description: "Open Hi-Hat Pad", defaultMidiNote: 46, isMainPad: true),
    PadDefinition(index: 8, name: "Pad 9", shortLabel: "EXT 1", description: "External Trigger 1 (Head)", defaultMidiNote: 43, isExternal: true),
    PadDefinition(index: 9, name: "Pad 9 R", shortLabel: "EXT 1 RIM", description: "External Trigger 1 (Rim)", defaultMidiNote: 58, isExternal: true),
    PadDefinition(index: 10, name: "Pad 10", shortLabel: "EXT 2", description: "External Trigger 2 (Head)", defaultMidiNote: 57, isExternal: true),
    PadDefinition(index: 11, name: "Pad 10 R", shortLabel: "EXT 2 RIM", description: "External Trigger 2 (Rim)", defaultMidiNote: 52, isExternal: true),
    PadDefinition(index: 12, name: "Pad 11 PDL", shortLabel: "KICK PDL", description: "Bass Drum Foot Pedal", defaultMidiNote: 35, isPedal: true),
    PadDefinition(index: 13, name: "Pad 12 PDL", shortLabel: "HH CTRL", description: "Hi-Hat Control Pedal", defaultMidiNote: 44, isPedal: true),
    PadDefinition(index: 14, name: "Pad 12 SPL", shortLabel: "SPLIT", description: "Split / Sub Trigger Zone", defaultMidiNote: 39, isExternal: true),
  ];

  static PadDefinition byIndex(int idx) {
    if (idx >= 0 && idx < allPads.length) return allPads[idx];
    return allPads[0];
  }

  static String noteNumberToName(int note) {
    const noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"];
    final octave = (note ~/ 12) - 1;
    final name = noteNames[note % 12];
    return "$name$octave";
  }
}

