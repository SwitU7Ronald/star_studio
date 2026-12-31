import 'package:flutter/foundation.dart';

class AudioEngine {
  static final AudioEngine _instance = AudioEngine._internal();
  factory AudioEngine() => _instance;
  AudioEngine._internal();

  bool isMuted = false;
  double masterVolume = 0.85;

  void playPadSound(int padIndex, {int velocity = 100, int voiceId = 1}) {
    if (isMuted) return;
    final gain = (velocity / 127.0).clamp(0.1, 1.0) * masterVolume;
    _triggerSound(padIndex, gain, voiceId);
  }

  void _triggerSound(int padIndex, double gain, int voiceId) {
    debugPrint("Audition [Rockstar PAD20 PRO ADVANCED]: Pad $padIndex (${getSoundTypeForPad(padIndex)}) - Gain: ${gain.toStringAsFixed(2)}, Voice: $voiceId");
  }

  String getSoundTypeForPad(int padIndex) {
    switch (padIndex) {
      case 0: return "Crash Cymbal";
      case 1: return "High Tom";
      case 2: return "Low Tom";
      case 3: return "Ride Cymbal";
      case 4: return "Bass Kick (Surdo/Dhol)";
      case 5: return "Snare (Pandeiro/Ta)";
      case 6: return "Closed Hi-Hat (Claves/Dandiya)";
      case 7: return "Open Hi-Hat";
      case 8: return "Ext 1 Head (Timbale)";
      case 9: return "Ext 1 Rim (Claves)";
      case 10: return "Ext 2 Head (Cowbell)";
      case 11: return "Ext 2 Rim (Surdo 3)";
      case 12: return "Kick Pedal";
      case 13: return "Hi-Hat Control Pedal";
      case 14: return "Split Zone (Tambourine)";
      default: return "Percussion";
    }
  }
}

