import 'package:flutter/material.dart';

class AppNavTabItem {
  final String label;
  final IconData icon;

  const AppNavTabItem({required this.label, required this.icon});
}

class AppConstants {
  static const String appTitle = 'Rockstar PAD20 PRO ADVANCED - Studio Assistant';
  static const String modelName = 'Rockstar PAD20 PRO ADVANCED';
  static const String hardwareManufacturer = 'Rockstar';
  static const String appVersion = '2.0.0 (Advanced Pro Edition)';

  // Hardware Specifications
  static const int totalZones = 15;
  static const int mainPadsCount = 8;
  static const int auxPadsCount = 7;

  // Memory Banks
  static const int presetKitsCount = 50; // Kits 001 - 050 (Read-only Hardware ROM)
  static const int userKitsCount = 50;   // Kits 051 - 100 (User Flash RAM)
  static const int totalKitsCount = 100;
  static const int minUserKitId = 51;
  static const int maxUserKitId = 100;

  static const int presetPatternsCount = 50; // Patterns 001 - 050
  static const int userPatternsCount = 50;   // Patterns 051 - 100
  static const int totalPatternsCount = 100;
  static const int minUserPatternId = 51;
  static const int maxUserPatternId = 100;

  static const int maxSongSteps = 128;
  static const int totalSongsCount = 100;

  // Centralized Storage Directories
  static const String kitDirectory = 'Upload/Kit/';
  static const String patternDirectory = 'Upload/Ptn/';
  static const String songDirectory = 'Upload/Song/';
  static const String mapDirectory = 'Upload/Map/';
  static const String backupDirectory = 'Backup/';
  static const String queuedDirectory = 'Upload/Queued/';
  static const String rootUploadDirectory = 'Upload/';

  // Centralized Default Sample Files
  static const String sampleUserKitPath = 'Upload/Kit/Kit051.kit';
  static const String defaultMapFile = 'Upload/Map/Config001.map';
  static const String backupManifestFileName = 'backup_manifest.json';

  // Standard File Extensions
  static const String extKit = '.kit';
  static const String extPattern = '.ptn';
  static const String extSong = '.song';
  static const String extMap = '.map';
  static const String extJson = '.json';

  // Micro-timing & Velocity
  static const int ppqnResolution = 192; // 192 ticks per quarter note
  static const int maxVelocity = 127;
  static const int minVelocity = 1;
  static const int defaultVelocity = 100;

  // Primary App Navigation Tabs
  static const List<AppNavTabItem> navigationTabs = [
    AppNavTabItem(label: "1. DRUM KITS", icon: Icons.album_outlined),
    AppNavTabItem(label: "2. SETUP & MAP", icon: Icons.piano_rounded),
    AppNavTabItem(label: "3. SEQUENCER", icon: Icons.grid_on_rounded),
    AppNavTabItem(label: "4. SONG ARRANGER", icon: Icons.queue_music_rounded),
    AppNavTabItem(label: "5. SYS-EX BACKUP", icon: Icons.cloud_sync_rounded),
  ];

  // Hardware Safety
  static bool isSlotProtected(int slot) => slot >= 1 && slot <= 50;

  static const String firmwareProtectionGuarantee =
      'HARDWARE FIRMWARE SAFEGUARD ACTIVE: Direct firmware flashing and ROM bootloader '
      'writes are prohibited. Memory exchange is confined exclusively to MMA MIDI File '
      'Dump packets targeting User Slots (Kit 051-100, Ptn 051-100, Songs, Maps).';
}
