import '../../../core/constants/hardware_constants.dart';
import '../../../shared/models/pad_definition.dart';

class LayerConfig {
  int layerIndex; // 0: L1, 1: L2, 2: L3
  int voiceId;
  String voiceName;
  int volume; // 0..32
  int pan; // -8..8 (L8..CTR..R8)
  int reverb; // 0..32 (FX Level)
  int pitch; // -12..12 semitones
  int curve; // 0..29 (30 Velocity Curves from Hardware Manual)
  int decay; // -5..0 (Hardware Accurate Decay)
  bool repeat; // true / false
  int repeatRate; // 0: OFF, 1: 1/2, 2: 1/3, 3: 1/4, 4: 1/6, 5: 1/8
  int repeatTimes; // 0: OFF, 2: 2, 3: 3, 4: 4, 5: 5, 6: 6, 7: 7, 8: 8
  int exclusiveGroup; // 0: Off, 1: Group 1 (Hi-Hat Cut), 2: Group 2 (Percussion Choke)
  bool isMono; // false: Polyphony (default), true: Monophony

  LayerConfig({
    required this.layerIndex,
    this.voiceId = 1,
    this.voiceName = "Standard Voice",
    this.volume = 28,
    this.pan = 0,
    this.reverb = 12,
    this.pitch = 0,
    this.curve = 0,
    this.decay = 0,
    this.repeat = false,
    this.repeatRate = 0,
    this.repeatTimes = 0,
    this.exclusiveGroup = 0,
    this.isMono = false,
  });

  LayerConfig copyWith({
    int? layerIndex,
    int? voiceId,
    String? voiceName,
    int? volume,
    int? pan,
    int? reverb,
    int? pitch,
    int? curve,
    int? decay,
    bool? repeat,
    int? repeatRate,
    int? repeatTimes,
    int? exclusiveGroup,
    bool? isMono,
  }) {
    return LayerConfig(
      layerIndex: layerIndex ?? this.layerIndex,
      voiceId: voiceId ?? this.voiceId,
      voiceName: voiceName ?? this.voiceName,
      volume: volume ?? this.volume,
      pan: pan ?? this.pan,
      reverb: reverb ?? this.reverb,
      pitch: pitch ?? this.pitch,
      curve: curve ?? this.curve,
      decay: decay ?? this.decay,
      repeat: repeat ?? this.repeat,
      repeatRate: repeatRate ?? this.repeatRate,
      repeatTimes: repeatTimes ?? this.repeatTimes,
      exclusiveGroup: exclusiveGroup ?? this.exclusiveGroup,
      isMono: isMono ?? this.isMono,
    );
  }

  factory LayerConfig.fromJson(Map<String, dynamic> json) {
    return LayerConfig(
      layerIndex: json['layerIndex'] as int? ?? 0,
      voiceId: json['voiceId'] as int? ?? 1,
      voiceName: json['voiceName'] as String? ?? 'Voice',
      volume: json['volume'] as int? ?? 28,
      pan: json['pan'] as int? ?? 0,
      reverb: json['reverb'] as int? ?? 12,
      pitch: json['pitch'] as int? ?? 0,
      curve: json['curve'] as int? ?? 0,
      decay: json['decay'] as int? ?? 0,
      repeat: json['repeat'] as bool? ?? false,
      repeatRate: json['repeatRate'] as int? ?? 0,
      repeatTimes: json['repeatTimes'] as int? ?? 0,
      exclusiveGroup: json['exclusiveGroup'] as int? ?? 0,
      isMono: json['isMono'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'layerIndex': layerIndex,
      'voiceId': voiceId,
      'voiceName': voiceName,
      'volume': volume,
      'pan': pan,
      'reverb': reverb,
      'pitch': pitch,
      'curve': curve,
      'decay': decay,
      'repeat': repeat,
      'repeatRate': repeatRate,
      'repeatTimes': repeatTimes,
      'exclusiveGroup': exclusiveGroup,
      'isMono': isMono,
    };
  }
}

class PadKitConfig {
  final int padIndex;
  final String padName;
  final List<LayerConfig> layers;

  PadKitConfig({
    required this.padIndex,
    required this.padName,
    List<LayerConfig>? layers,
  }) : layers = layers ?? [
          LayerConfig(layerIndex: 0),
          LayerConfig(layerIndex: 1, volume: 0),
          LayerConfig(layerIndex: 2, volume: 0),
        ];

  LayerConfig get primaryLayer => layers[0];

  PadKitConfig copyWith({
    int? padIndex,
    String? padName,
    List<LayerConfig>? layers,
  }) {
    return PadKitConfig(
      padIndex: padIndex ?? this.padIndex,
      padName: padName ?? this.padName,
      layers: layers ?? this.layers.map((l) => l.copyWith()).toList(),
    );
  }

  factory PadKitConfig.fromJson(Map<String, dynamic> json) {
    final list = (json['layers'] as List<dynamic>?)
            ?.map((e) => LayerConfig.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];

    while (list.length < 3) {
      list.add(LayerConfig(layerIndex: list.length, volume: 0));
    }

    return PadKitConfig(
      padIndex: json['padIndex'] as int? ?? 0,
      padName: json['padName'] as String? ?? 'Pad',
      layers: list,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'padIndex': padIndex,
      'padName': padName,
      'layers': layers.map((e) => e.toJson()).toList(),
    };
  }
}

class KitModel {
  int id; // 1..100 (51..100 for user kits)
  String name;
  int masterVolume; // 0..32
  bool fxOn; // FX ON / OFF
  int fxType; // 0..7 (Room 1, Room 2, Hall 1, Hall 2, Plate, Delay, Pan Delay, Chorus)
  int fxTime; // 0..32
  int fxLevel; // 0..32
  int kitLinkMode; // 0: Ptn (Auto), 1: Manual
  List<PadKitConfig> pads;

  KitModel({
    required this.id,
    required this.name,
    this.masterVolume = 30,
    this.fxOn = true,
    this.fxType = 0,
    this.fxTime = 16,
    this.fxLevel = 20,
    this.kitLinkMode = 0,
    required this.pads,
  });

  bool get isUserKit => id >= 51 && id <= 100;
  bool get isPresetRom => id >= 1 && id <= 50;

  static const List<String> fxTypeNames = HardwareConstants.fxTypeNames;
  static const List<String> velocityCurveNames = HardwareConstants.velocityCurveNames;

  static KitModel createDefault({int id = 51, String name = "UserKit051"}) {
    final list = <PadKitConfig>[];
    for (int i = 0; i < 15; i++) {
      final def = PadDefinition.byIndex(i);
      list.add(PadKitConfig(
        padIndex: i,
        padName: def.name,
        layers: [
          LayerConfig(
            layerIndex: 0,
            voiceId: _defaultVoiceForPad(i),
            voiceName: _defaultVoiceNameForPad(i),
            volume: 28,
            pan: 0,
            reverb: 14,
            pitch: 0,
            decay: 0,
            curve: 0,
          ),
          LayerConfig(layerIndex: 1, volume: 0, decay: 0, curve: 0),
          LayerConfig(layerIndex: 2, volume: 0, decay: 0, curve: 0),
        ],
      ));
    }
    return KitModel(
      id: id,
      name: name,
      masterVolume: 30,
      fxOn: true,
      fxType: 0,
      fxTime: 16,
      fxLevel: 20,
      kitLinkMode: 0,
      pads: list,
    );
  }

  static int _defaultVoiceForPad(int idx) {
    switch (idx) {
      case 0: return 642; // Crash Cymbal
      case 1: return 580; // High Tom
      case 2: return 582; // Low Tom
      case 3: return 650; // Ride Cymbal
      case 4: return 820; // Surdo 1 (Dhol Bass)
      case 5: return 828; // Pandeiro 08 Side Edge (Snare/Ta)
      case 6: return 840; // Claves 1 (Dandiya Click)
      case 7: return 680; // Hi-Hat Open
      case 8: return 812; // Timbale High
      case 9: return 841; // Claves 2
      case 10: return 850; // Cowbell Synth
      case 11: return 822; // Surdo 3
      case 12: return 820; // Pedal Bass
      case 13: return 835; // Tambourine Indian
      case 14: return 834; // Split Zone
      default: return 820;
    }
  }

  static String _defaultVoiceNameForPad(int idx) {
    switch (idx) {
      case 0: return "Crash Cymbal Acc 1";
      case 1: return "Tom Rock 01 High";
      case 2: return "Tom Rock 01 Low";
      case 3: return "Ride Cymbal Acc 6";
      case 4: return "Surdo 1 (Dhol Bass)";
      case 5: return "Pandeiro 08 Side Edge";
      case 6: return "Claves 1 (Dandiya Click)";
      case 7: return "Hi-Hat Open Rock";
      case 8: return "Timbale 1 High";
      case 9: return "Claves 2";
      case 10: return "Cowbell Synth 5";
      case 11: return "Surdo 3";
      case 12: return "Surdo 1 (Dhol Bass)";
      case 13: return "Tambourine Indian 08";
      case 14: return "Tambourine Indian 07";
      default: return "Percussion";
    }
  }

  KitModel copyWith({
    int? id,
    String? name,
    int? masterVolume,
    bool? fxOn,
    int? fxType,
    int? fxTime,
    int? fxLevel,
    int? kitLinkMode,
    List<PadKitConfig>? pads,
  }) {
    return KitModel(
      id: id ?? this.id,
      name: name ?? this.name,
      masterVolume: masterVolume ?? this.masterVolume,
      fxOn: fxOn ?? this.fxOn,
      fxType: fxType ?? this.fxType,
      fxTime: fxTime ?? this.fxTime,
      fxLevel: fxLevel ?? this.fxLevel,
      kitLinkMode: kitLinkMode ?? this.kitLinkMode,
      pads: pads ?? this.pads.map((p) => p.copyWith()).toList(),
    );
  }
}
