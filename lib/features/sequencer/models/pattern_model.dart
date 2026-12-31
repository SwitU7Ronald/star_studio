enum PatternSegmentType {
  aMain("A Main"),
  aFill("A Fill"),
  bMain("B Main"),
  bFill("B Fill");

  final String label;
  const PatternSegmentType(this.label);
}

class NoteEvent {
  final int padIndex;
  final int step; // 0..15 (or up to 31 for 2 bars)
  int tick; // 0..191 PPQN
  int velocity; // 1..127

  NoteEvent({
    required this.padIndex,
    required this.step,
    this.tick = 0,
    this.velocity = 100,
  });

  NoteEvent copyWith({
    int? padIndex,
    int? step,
    int? tick,
    int? velocity,
  }) {
    return NoteEvent(
      padIndex: padIndex ?? this.padIndex,
      step: step ?? this.step,
      tick: tick ?? this.tick,
      velocity: velocity ?? this.velocity,
    );
  }

  factory NoteEvent.fromJson(Map<String, dynamic> json) {
    return NoteEvent(
      padIndex: json['padIndex'] as int? ?? 0,
      step: json['step'] as int? ?? 0,
      tick: json['tick'] as int? ?? 0,
      velocity: json['velocity'] as int? ?? 100,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'padIndex': padIndex,
      'step': step,
      'tick': tick,
      'velocity': velocity,
    };
  }
}

class SegmentData {
  final PatternSegmentType segmentType;
  int totalSteps; // 16 for 4 beats (16th notes), or 32 for 8 beats
  List<NoteEvent> notes;

  SegmentData({
    required this.segmentType,
    this.totalSteps = 16,
    List<NoteEvent>? notes,
  }) : notes = notes ?? [];

  bool hasNote(int padIndex, int step) {
    return notes.any((n) => n.padIndex == padIndex && n.step == step);
  }

  NoteEvent? getNote(int padIndex, int step) {
    try {
      return notes.firstWhere((n) => n.padIndex == padIndex && n.step == step);
    } catch (_) {
      return null;
    }
  }

  void toggleNote(int padIndex, int step, {int velocity = 100}) {
    final idx = notes.indexWhere((n) => n.padIndex == padIndex && n.step == step);
    if (idx != -1) {
      notes.removeAt(idx);
    } else {
      notes.add(NoteEvent(padIndex: padIndex, step: step, velocity: velocity));
    }
  }

  void clearPad(int padIndex) {
    notes.removeWhere((n) => n.padIndex == padIndex);
  }

  void clearAll() {
    notes.clear();
  }

  SegmentData copyWith({
    PatternSegmentType? segmentType,
    int? totalSteps,
    List<NoteEvent>? notes,
  }) {
    return SegmentData(
      segmentType: segmentType ?? this.segmentType,
      totalSteps: totalSteps ?? this.totalSteps,
      notes: notes ?? this.notes.map((n) => n.copyWith()).toList(),
    );
  }
}

class PatternModel {
  int id; // 1..100 (51..100 for user patterns)
  String name;
  int tempo; // 40..240 BPM
  int numerator;
  int denominator;
  List<SegmentData> segments;

  PatternModel({
    required this.id,
    required this.name,
    this.tempo = 120,
    this.numerator = 4,
    this.denominator = 4,
    List<SegmentData>? segments,
  }) : segments = segments ?? [
          SegmentData(segmentType: PatternSegmentType.aMain),
          SegmentData(segmentType: PatternSegmentType.aFill),
          SegmentData(segmentType: PatternSegmentType.bMain),
          SegmentData(segmentType: PatternSegmentType.bFill),
        ];

  SegmentData get aMain => segments[0];
  SegmentData get aFill => segments[1];
  SegmentData get bMain => segments[2];
  SegmentData get bFill => segments[3];

  int get totalNotesCount => segments.fold<int>(0, (sum, seg) => sum + seg.notes.length);

  SegmentData getSegment(PatternSegmentType type) {
    return segments.firstWhere((s) => s.segmentType == type, orElse: () => aMain);
  }

  static PatternModel createDefault({int id = 51, String name = "Garba112"}) {
    final model = PatternModel(
      id: id,
      name: name,
      tempo: 112,
    );

    // Default Indian Percussion groove on A Main:
    // Kick (Pad 4) on steps 0, 8
    model.aMain.toggleNote(4, 0, velocity: 115);
    model.aMain.toggleNote(4, 8, velocity: 110);
    // Snare / Ta (Pad 5) on steps 4, 12
    model.aMain.toggleNote(5, 4, velocity: 105);
    model.aMain.toggleNote(5, 12, velocity: 105);
    // Claves / Dandiya (Pad 6) on every other step
    for (int i = 0; i < 16; i += 2) {
      model.aMain.toggleNote(6, i, velocity: 95);
    }

    return model;
  }

  PatternModel copyWith({
    int? id,
    String? name,
    int? tempo,
    int? numerator,
    int? denominator,
    List<SegmentData>? segments,
  }) {
    return PatternModel(
      id: id ?? this.id,
      name: name ?? this.name,
      tempo: tempo ?? this.tempo,
      numerator: numerator ?? this.numerator,
      denominator: denominator ?? this.denominator,
      segments: segments ?? this.segments.map((s) => s.copyWith()).toList(),
    );
  }
}

