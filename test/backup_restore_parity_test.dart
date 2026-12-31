// ignore_for_file: avoid_print
import 'dart:typed_data';
import 'package:rockstar_pad20_pro_advanced/core/protocol/sysex_protocol.dart';
import 'package:rockstar_pad20_pro_advanced/features/backup_sysex/models/backup_file_item.dart';
import 'package:rockstar_pad20_pro_advanced/features/backup_sysex/repository/backup_repository.dart';
import 'package:rockstar_pad20_pro_advanced/features/settings/models/app_settings.dart';

void main() async {
  int passed = 0;
  int failed = 0;

  void expect(bool condition, String description) {
    if (condition) {
      print('  [PASS] $description');
      passed++;
    } else {
      print('  [FAIL] $description');
      failed++;
    }
  }

  print('============================================================');
  print(' ROCKSTAR PAD20 PRO ADVANCED - BACKUP/RESTORE PARITY TEST   ');
  print('============================================================\n');

  final repo = BackupRepository();

  // --- 1. Resident Files Query ---
  print('--- 1. Resident Files Catalog ---');
  final residentFiles = await repo.queryResidentFiles();
  expect(residentFiles.length == 301, 'Resident files total count is 301 (100 kits + 100 ptns + 100 songs + 1 map)');

  final romKits = residentFiles.where((f) => f.fileType == BackupFileType.kit && !f.isUserSlot).toList();
  expect(romKits.length == 50, 'Exactly 50 Factory ROM Kits (Kit001 - Kit050) marked as read-only');

  final userKits = residentFiles.where((f) => f.fileType == BackupFileType.kit && f.isUserSlot).toList();
  expect(userKits.length == 50, 'Exactly 50 User Flash Kits (Kit051 - Kit100) marked as backup/restore ready');

  final romPtns = residentFiles.where((f) => f.fileType == BackupFileType.pattern && !f.isUserSlot).toList();
  expect(romPtns.length == 50, 'Exactly 50 Factory Preset Patterns (Ptn001 - Ptn050) marked as read-only');

  final userPtns = residentFiles.where((f) => f.fileType == BackupFileType.pattern && f.isUserSlot).toList();
  expect(userPtns.length == 50, 'Exactly 50 User Patterns (Ptn051 - Ptn100) marked as backup/restore ready');

  final userSongs = residentFiles.where((f) => f.fileType == BackupFileType.song).toList();
  expect(userSongs.length == 100, 'Exactly 100 Songs (Song001 - Song100) verified');

  final maps = residentFiles.where((f) => f.fileType == BackupFileType.map).toList();
  expect(maps.length == 1 && maps.first.fileSizeBytes == 62, 'Global Config001.map is 62 bytes');

  // --- 2. Hardware Safety Interlocks in Batch Download ---
  print('\n--- 2. Hardware Safety Interlocks in Batch Download ---');
  bool romDownloadBlocked = false;
  try {
    await repo.batchDownloadFiles([
      const BackupFileItem(
        fileName: 'Kit010.kit',
        fileType: BackupFileType.kit,
        slotNumber: 10,
        fileSizeBytes: 384,
        isUserSlot: false, // ROM slot
      ),
    ], onProgress: (_, __, ___, ____) {});
  } catch (e) {
    romDownloadBlocked = e.toString().contains('Hardware Safety Interlock');
  }
  expect(romDownloadBlocked, 'Batch download blocks writing to Factory ROM slot 10');

  bool userSlotDownloadAllowed = false;
  try {
    await repo.batchDownloadFiles([
      const BackupFileItem(
        fileName: 'Kit055.kit',
        fileType: BackupFileType.kit,
        slotNumber: 55,
        fileSizeBytes: 384,
        isUserSlot: true, // User slot
      ),
    ], onProgress: (_, __, ___, ____) {});
    userSlotDownloadAllowed = true;
  } catch (e) {
    userSlotDownloadAllowed = false;
  }
  expect(userSlotDownloadAllowed, 'Batch download succeeds for User slot 55');

  // --- 3. Packetization & XOR Checksums ---
  print('\n--- 3. Packetization & XOR Checksums ---');
  final sampleKitBytes = Uint8List(384);
  for (int i = 0; i < 384; i++) {
    sampleKitBytes[i] = i % 128;
  }

  final packets = SysexProtocol.packetizeFile(sampleKitBytes);
  expect(packets.length == 6, '384 bytes packetizes into exactly 6 packets (64B each)');

  // Extract payloads from packets and verify reassembly
  final extractedPayloads = <Uint8List>[];
  for (var pkt in packets) {
    // Header is 6 bytes: F0 7E 7F 07 02 packetNum
    // Tail is 2 bytes: checksum F7
    final payload = pkt.sublist(6, pkt.length - 2);
    extractedPayloads.add(payload);
  }
  final reassembled = SysexProtocol.reassemblePayloads(extractedPayloads);
  expect(reassembled.length == 384, 'Reassembled payload length is 384 bytes');

  bool matchesOriginal = true;
  for (int i = 0; i < 384; i++) {
    if (reassembled[i] != sampleKitBytes[i]) {
      matchesOriginal = false;
      break;
    }
  }
  expect(matchesOriginal, 'Reassembled binary data matches original bit-for-bit');

  // --- 4. Settings Defaults & Reset Verification ---
  print('\n--- 4. Settings Defaults & Preferences ---');
  final settings = AppSettings();
  expect(settings.kitFolder == 'Upload/Kit/', 'Default kit folder is Upload/Kit/');
  expect(settings.patternFolder == 'Upload/Ptn/', 'Default pattern folder is Upload/Ptn/');
  expect(settings.songFolder == 'Upload/Song/', 'Default song folder is Upload/Song/');
  expect(settings.mapFolder == 'Upload/Map/', 'Default map folder is Upload/Map/');
  expect(settings.backupFolder == 'Backup/', 'Default backup folder is Backup/');
  expect(settings.isGetFileInfo == true, 'isGetFileInfo defaults to true');
  expect(settings.isCoverOrg == false, 'isCoverOrg defaults to false');
  expect(settings.isRemKitFiles == true, 'isRemKitFiles defaults to true');
  expect(settings.isRemPtnFiles == true, 'isRemPtnFiles defaults to true');
  expect(settings.isRemSongFiles == true, 'isRemSongFiles defaults to true');
  expect(settings.isRemMapFiles == true, 'isRemMapFiles defaults to true');

  // --- 5. Backup Title, Description & Metadata Manifest ---
  print('\n--- 5. Backup Title, Description & Metadata Manifest ---');
  final testFiles = [
    const BackupFileItem(
      fileName: 'Kit051.kit',
      fileType: BackupFileType.kit,
      slotNumber: 51,
      fileSizeBytes: 384,
      isUserSlot: true,
      isResidentOnDevice: true,
    ),
    const BackupFileItem(
      fileName: 'Config001.map',
      fileType: BackupFileType.map,
      slotNumber: 1,
      fileSizeBytes: 62,
      isUserSlot: true,
      isResidentOnDevice: true,
    ),
  ];

  final meta = await repo.batchBackupFiles(
    testFiles,
    'test/temp_backup/',
    title: 'Garba Tour 2026',
    description: 'Custom tuned Indian Dholak and Garba kits for stage performance',
    onProgress: (_, __, ___, ____) {},
  );

  expect(meta.title == 'Garba Tour 2026', 'Backup metadata stores custom title');
  expect(meta.description.contains('Garba kits'), 'Backup metadata stores custom description');
  expect(meta.hardwareModel == 'Rockstar PAD20 PRO ADVANCED', 'Backup metadata hardwareModel matches');
  expect(meta.totalFiles == 2, 'Backup metadata totalFiles count is 2');
  expect(meta.kitCount == 1 && meta.mapCount == 1, 'Backup metadata per-type breakdown verified');

  print('\n============================================================');
  print(' RESULTS: $passed PASSED, $failed FAILED');
  print('============================================================');

  if (failed > 0) {
    throw Exception('$failed tests failed');
  }
}
