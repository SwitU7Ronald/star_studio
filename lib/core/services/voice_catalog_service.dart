import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../shared/models/voice_item.dart';

class VoiceCatalogService {
  static final VoiceCatalogService _instance = VoiceCatalogService._internal();
  factory VoiceCatalogService() => _instance;
  VoiceCatalogService._internal();

  List<VoiceItem> _voices = [];
  bool _isLoaded = false;

  List<VoiceItem> get allVoices => _voices;
  bool get isLoaded => _isLoaded;

  Future<void> loadVoices() async {
    if (_isLoaded && _voices.isNotEmpty) return;
    try {
      final str = await rootBundle.loadString('assets/data/voices.json');
      final List<dynamic> raw = json.decode(str);
      _voices = raw.map((v) => VoiceItem.fromJson(v as Map<String, dynamic>)).toList();
      _isLoaded = true;
      debugPrint("Loaded ${_voices.length} voices for Rockstar PAD20 PRO ADVANCED.");
    } catch (e) {
      debugPrint("VoiceCatalogService loadVoices error: $e");
      // Fallback essential Indian and percussion voices
      _voices = const [
        VoiceItem(id: 820, name: "Surdo 1 (Dhol Bass)", shortName: "Surdo1", category: "Indian & Latin"),
        VoiceItem(id: 821, name: "Surdo 2", shortName: "Surdo2", category: "Indian & Latin"),
        VoiceItem(id: 822, name: "Surdo 3", shortName: "Surdo3", category: "Indian & Latin"),
        VoiceItem(id: 828, name: "Pandeiro 08 Side Edge", shortName: "Pand08", category: "Indian & Latin"),
        VoiceItem(id: 834, name: "Tambourine Indian 07", shortName: "TbInd7", category: "Indian & Latin"),
        VoiceItem(id: 835, name: "Tambourine Indian 08", shortName: "TbInd8", category: "Indian & Latin"),
        VoiceItem(id: 840, name: "Claves 1 (Dandiya Click)", shortName: "Clav1", category: "Indian & Latin"),
        VoiceItem(id: 841, name: "Claves 2", shortName: "Clav2", category: "Indian & Latin"),
        VoiceItem(id: 812, name: "Timbale 1 High", shortName: "Tmb1Hi", category: "Percussion"),
        VoiceItem(id: 850, name: "Cowbell Synth 5", shortName: "Cowb5", category: "Percussion"),
        VoiceItem(id: 580, name: "Tom Rock 01 High", shortName: "TomRkHi", category: "Tom"),
        VoiceItem(id: 582, name: "Tom Rock 01 Low", shortName: "TomRkLo", category: "Tom"),
        VoiceItem(id: 642, name: "Crash Cymbal Acc 1", shortName: "Crsh1", category: "Cymbal"),
        VoiceItem(id: 650, name: "Ride Cymbal Acc 6", shortName: "Ride6", category: "Cymbal"),
        VoiceItem(id: 680, name: "Hi-Hat Open Rock", shortName: "HHOpen", category: "Hi-Hat"),
      ];
      _isLoaded = true;
    }
  }
}

