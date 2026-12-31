class AppSettings {
  bool isGetFileInfo;
  bool isCoverOrg;
  bool isRemPtnFiles;
  bool isRemSongFiles;
  bool isRemKitFiles;
  bool isRemMapFiles;

  String patternFolder;
  String songFolder;
  String kitFolder;
  String mapFolder;
  String defaultConfigFile;
  String backupFolder;

  // Hardware Safety Guardrail Interlock
  final bool firmwareWriteProtection; // Strictly true: Blocks bootloader/firmware writes
  final bool userSlotsOnly; // Strictly true: Confines kit numbers to 051-100 to protect ROM presets

  AppSettings({
    this.isGetFileInfo = true,
    this.isCoverOrg = false,
    this.isRemPtnFiles = true,
    this.isRemSongFiles = true,
    this.isRemKitFiles = true,
    this.isRemMapFiles = true,
    this.patternFolder = "Upload/Ptn/",
    this.songFolder = "Upload/Song/",
    this.kitFolder = "Upload/Kit/",
    this.mapFolder = "Upload/Map/",
    this.defaultConfigFile = "Upload/Map/Config001.map",
    this.backupFolder = "Backup/",
    this.firmwareWriteProtection = true,
    this.userSlotsOnly = true,
  });

  AppSettings copyWith({
    bool? isGetFileInfo,
    bool? isCoverOrg,
    bool? isRemPtnFiles,
    bool? isRemSongFiles,
    bool? isRemKitFiles,
    bool? isRemMapFiles,
    String? patternFolder,
    String? songFolder,
    String? kitFolder,
    String? mapFolder,
    String? defaultConfigFile,
    String? backupFolder,
  }) {
    return AppSettings(
      isGetFileInfo: isGetFileInfo ?? this.isGetFileInfo,
      isCoverOrg: isCoverOrg ?? this.isCoverOrg,
      isRemPtnFiles: isRemPtnFiles ?? this.isRemPtnFiles,
      isRemSongFiles: isRemSongFiles ?? this.isRemSongFiles,
      isRemKitFiles: isRemKitFiles ?? this.isRemKitFiles,
      isRemMapFiles: isRemMapFiles ?? this.isRemMapFiles,
      patternFolder: patternFolder ?? this.patternFolder,
      songFolder: songFolder ?? this.songFolder,
      kitFolder: kitFolder ?? this.kitFolder,
      mapFolder: mapFolder ?? this.mapFolder,
      defaultConfigFile: defaultConfigFile ?? this.defaultConfigFile,
      backupFolder: backupFolder ?? this.backupFolder,
      firmwareWriteProtection: true,
      userSlotsOnly: true,
    );
  }
}

