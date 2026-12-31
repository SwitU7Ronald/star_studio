enum SongStepType {
  aMain("A Main"),
  aFill("A Fill"),
  aMainPlusFill("A Main + A Fill"),
  bMain("B Main"),
  bFill("B Fill"),
  bMainPlusFill("B Main + B Fill");

  final String label;
  const SongStepType(this.label);
}

class SongStep {
  int patternNo; // 1..100
  SongStepType stepType;
  int fillInsertTicks; // 0..PPQN ticks (e.g. 000:000)
  int repeatCount;

  SongStep({
    required this.patternNo,
    required this.stepType,
    this.fillInsertTicks = 0,
    this.repeatCount = 1,
  });

  SongStep copyWith({
    int? patternNo,
    SongStepType? stepType,
    int? fillInsertTicks,
    int? repeatCount,
  }) {
    return SongStep(
      patternNo: patternNo ?? this.patternNo,
      stepType: stepType ?? this.stepType,
      fillInsertTicks: fillInsertTicks ?? this.fillInsertTicks,
      repeatCount: repeatCount ?? this.repeatCount,
    );
  }

  factory SongStep.fromJson(Map<String, dynamic> json) {
    final typeStr = json['stepType'] as String? ?? 'aMain';
    final type = SongStepType.values.firstWhere(
      (e) => e.name == typeStr,
      orElse: () => SongStepType.aMain,
    );

    return SongStep(
      patternNo: json['patternNo'] as int? ?? 1,
      stepType: type,
      fillInsertTicks: json['fillInsertTicks'] as int? ?? 0,
      repeatCount: json['repeatCount'] as int? ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'patternNo': patternNo,
      'stepType': stepType.name,
      'fillInsertTicks': fillInsertTicks,
      'repeatCount': repeatCount,
    };
  }
}

class SongModel {
  int id;
  String name;
  List<SongStep> steps;

  SongModel({
    required this.id,
    required this.name,
    List<SongStep>? steps,
  }) : steps = steps ?? [];

  static SongModel createDefault({int id = 1, String name = "Song001"}) {
    return SongModel(
      id: id,
      name: name,
      steps: [
        SongStep(patternNo: 51, stepType: SongStepType.aMain, repeatCount: 4),
        SongStep(patternNo: 51, stepType: SongStepType.aMainPlusFill, fillInsertTicks: 192),
        SongStep(patternNo: 51, stepType: SongStepType.bMain, repeatCount: 4),
        SongStep(patternNo: 51, stepType: SongStepType.bFill),
      ],
    );
  }

  SongModel copyWith({
    int? id,
    String? name,
    List<SongStep>? steps,
  }) {
    return SongModel(
      id: id ?? this.id,
      name: name ?? this.name,
      steps: steps ?? this.steps.map((s) => s.copyWith()).toList(),
    );
  }
}

