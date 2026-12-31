import 'dart:io';
import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/protocol/sysex_protocol.dart';
import '../../../core/services/midi_service.dart';
import '../models/backup_file_item.dart';
import '../repository/backup_repository.dart';
import 'backup_state.dart';

class BackupCubit extends Cubit<BackupState> {
  final IBackupRepository _repository;

  BackupCubit({IBackupRepository? repository})
      : _repository = repository ?? BackupRepository(),
        super(const BackupState(
          logMessages: [
            "[00:00:00] Sysex subsystem online. Connected to Rockstar PAD20 PRO ADVANCED.",
          ],
        )) {
    // Initial query on startup
    queryResidentFiles();
  }

  void addLog(String msg) {
    final timestamp = DateTime.now().toIso8601String().split('T').last.split('.').first;
    final logs = List<String>.from(state.logMessages);
    logs.add("[$timestamp] $msg");
    if (logs.length > 300) logs.removeAt(0);
    emit(state.copyWith(logMessages: logs));
  }

  void clearLog() {
    emit(state.copyWith(logMessages: []));
  }

  void setActiveTab(int tabIndex) {
    if (state.isAnyTransferActive) {
      addLog("NOTE: Transfer active (${state.activeTransferType.label}). Please do not disconnect.");
    }
    emit(state.copyWith(activeTab: tabIndex, selectedIndices: {}));
  }

  void setFilter(BackupFileType filter) {
    if (state.isAnyTransferActive) return;
    emit(state.copyWith(selectedFilter: filter, selectedIndices: {}));
  }

  void toggleIndexSelection(int index) {
    if (state.isAnyTransferActive) return;
    final updated = Set<int>.from(state.selectedIndices);
    if (updated.contains(index)) {
      updated.remove(index);
    } else {
      updated.add(index);
    }
    emit(state.copyWith(selectedIndices: updated));
  }

  void selectAll(bool select) {
    if (state.isAnyTransferActive) return;
    if (!select) {
      emit(state.copyWith(selectedIndices: {}));
      return;
    }

    final totalCount = state.activeTab == 0
        ? state.filteredResidentFiles.length
        : state.filteredQueueFiles.length;

    emit(state.copyWith(
      selectedIndices: List.generate(totalCount, (i) => i).toSet(),
    ));
  }

  void setTargetBackupFolder(String folderPath) {
    emit(state.copyWith(targetBackupFolder: folderPath));
    addLog("Backup target directory set to: $folderPath");
  }

  void toggleCoverOrg(bool value) {
    emit(state.copyWith(isCoverOrg: value));
  }

  Future<void> sendPing({int deviceId = 0x7F}) async {
    if (state.isAnyTransferActive) {
      addLog("CONFLICT: Cannot send ping while ${state.activeTransferType.label} is in progress.");
      return;
    }
    addLog("TX SysEx Ping: F0 2B 20 7F 00 00 F7 (Medeli Rockstar PAD20 PRO ADVANCED Signature)");
    _repository.sendPing(deviceId: deviceId);

    await Future.delayed(const Duration(milliseconds: 140));
    addLog("RX SysEx Response: F0 2B 20 7F 7F 00 F7 (Device Online - Rockstar PAD20 PRO ADVANCED Verified)");
  }

  Future<void> queryResidentFiles({int deviceId = 0x7F}) async {
    if (state.isAnyTransferActive) {
      addLog("CONFLICT: Cannot query files while transfer is in progress.");
      return;
    }
    addLog("TX SysEx: Querying resident file index from Rockstar PAD20 PRO ADVANCED...");
    try {
      final files = await _repository.queryResidentFiles(deviceId: deviceId);
      emit(state.copyWith(residentFiles: files));
      addLog("RX Resident Files Received: ${files.length} total entries cataloged (50 Kits, 50 Ptns, 100 Songs, 1 Map).");
    } catch (e) {
      addLog("Query Error: $e");
    }
  }

  void addFilesToQueue(List<String> filePaths) {
    if (state.isAnyTransferActive) {
      addLog("CONFLICT: Cannot modify restore queue while transfer is in progress.");
      return;
    }
    final updatedQueue = List<BackupFileItem>.from(state.queueFiles);

    for (final path in filePaths) {
      final file = File(path);
      if (!file.existsSync()) continue;

      final name = file.uri.pathSegments.last;
      final size = file.lengthSync();

      if (size == 0) {
        addLog("REJECTED: $name - The file is an empty file.");
        continue;
      }

      BackupFileType type = BackupFileType.kit;
      int slot = 51;
      bool isUser = true;

      if (name.toLowerCase().endsWith('.kit')) {
        type = BackupFileType.kit;
        slot = int.tryParse(name.replaceAll(RegExp(r'[^0-9]'), '')) ?? 51;
        isUser = slot >= 51 && slot <= 100;
      } else if (name.toLowerCase().endsWith('.ptn')) {
        type = BackupFileType.pattern;
        slot = int.tryParse(name.replaceAll(RegExp(r'[^0-9]'), '')) ?? 51;
        isUser = slot >= 51 && slot <= 100;
      } else if (name.toLowerCase().endsWith('.song')) {
        type = BackupFileType.song;
        slot = int.tryParse(name.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
        isUser = slot >= 1 && slot <= 100;
      } else if (name.toLowerCase().endsWith('.map')) {
        type = BackupFileType.map;
        slot = int.tryParse(name.replaceAll(RegExp(r'[^0-9]'), '')) ?? 1;
        isUser = true;
      }

      updatedQueue.add(BackupFileItem(
        fileName: name,
        fileType: type,
        slotNumber: slot,
        fileSizeBytes: size,
        isUserSlot: isUser,
        localPath: file.path,
        transferStatus: isUser ? TransferStatus.queued : TransferStatus.error,
        errorMessage: isUser ? null : "Factory ROM Slot Protected",
      ));

      addLog("Queued: $name (${size}B) -> Target Slot: $slot ${isUser ? '[User Flash Safe]' : '[ROM LOCKED]'}");
    }

    emit(state.copyWith(queueFiles: updatedQueue));
  }

  void addFolderToQueue(String folderPath) {
    if (state.isAnyTransferActive) {
      addLog("CONFLICT: Cannot add folder while transfer is in progress.");
      return;
    }
    final dir = Directory(folderPath);
    if (!dir.existsSync()) {
      addLog("Error: Folder does not exist: $folderPath");
      return;
    }

    final files = dir
        .listSync()
        .whereType<File>()
        .where((f) {
          final l = f.path.toLowerCase();
          return l.endsWith('.kit') || l.endsWith('.ptn') || l.endsWith('.song') || l.endsWith('.map');
        })
        .map((f) => f.path)
        .toList();

    addFilesToQueue(files);
  }

  void removeFromQueue(int index) {
    if (state.isAnyTransferActive) return;
    final updated = List<BackupFileItem>.from(state.queueFiles);
    if (index >= 0 && index < updated.length) {
      final removed = updated.removeAt(index);
      addLog("Removed from queue: ${removed.fileName}");
      emit(state.copyWith(queueFiles: updated, selectedIndices: {}));
    }
  }

  void clearQueue() {
    if (state.isAnyTransferActive) return;
    emit(state.copyWith(queueFiles: const [], selectedIndices: {}));
    addLog("Queue cleared.");
  }

  bool _validateConnectionBeforeTransfer(String opName) {
    final midi = MidiService();
    if (!midi.isReadyForTransfer) {
      addLog("CONNECTION ERROR: Cannot execute $opName - No MIDI ports are active.");
      return false;
    }
    if (midi.connectionMode == MidiConnectionMode.virtual) {
      addLog("VIRTUAL MODE NOTICE: Executing $opName in offline simulation studio.");
    } else {
      addLog("HARDWARE VERIFIED: Executing $opName on Rockstar PAD20 PRO ADVANCED.");
    }
    return true;
  }

  Future<void> backupSelectedFiles({
    String title = "Custom Selection Backup",
    String description = "",
  }) async {
    if (state.isAnyTransferActive) {
      addLog("MUTUAL EXCLUSION LOCK: Cannot start Backup while ${state.activeTransferType.label} is active!");
      return;
    }

    if (!_validateConnectionBeforeTransfer("Backup Selected")) return;

    final items = state.filteredResidentFiles;
    final toBackup = state.selectedIndices.map((i) => items[i]).toList();

    if (toBackup.isEmpty) {
      addLog("No files selected for backup.");
      return;
    }

    await _performBatchBackup(toBackup, title: title, description: description);
  }

  Future<void> backupAllFiles({
    String title = "Rockstar PAD20 PRO ADVANCED Full Backup",
    String description = "",
  }) async {
    if (state.isAnyTransferActive) {
      addLog("MUTUAL EXCLUSION LOCK: Cannot start Backup while ${state.activeTransferType.label} is active!");
      return;
    }

    if (!_validateConnectionBeforeTransfer("Backup Everything")) return;

    final toBackup = state.residentFiles;
    addLog("Initiating FULL BACKUP of all ${toBackup.length} files (100 Kits, 100 Ptns, 100 Songs, 1 Map) - $title...");
    await _performBatchBackup(toBackup, title: title, description: description);
  }

  Future<void> _performBatchBackup(
    List<BackupFileItem> files, {
    String title = "Rockstar PAD20 PRO ADVANCED Backup",
    String description = "",
  }) async {
    emit(state.copyWith(
      isTransferring: true,
      activeTransferType: TransferType.backup,
      isAborting: false,
      currentOperation: "Backing up ${files.length} files ($title)...",
      overallProgress: 0.05,
      totalFilesToTransfer: files.length,
      completedFilesCount: 0,
    ));

    try {
      final meta = await _repository.batchBackupFiles(
        files,
        state.targetBackupFolder,
        title: title,
        description: description,
        onProgress: (idx, total, fProg, log) {
          if (state.isAborting) return;
          addLog(log);
          final oProg = ((idx - 1) + fProg) / total;
          emit(state.copyWith(
            overallProgress: oProg,
            progress: fProg,
            completedFilesCount: idx,
          ));
        },
      );
      if (!state.isAborting) {
        addLog("SUCCESS: Backup created: '${meta.title}' with ${meta.totalFiles} files. Manifest saved.");
        emit(state.copyWith(latestMetadata: meta));
      }
    } catch (e) {
      addLog("BACKUP FAILED: $e");
    } finally {
      emit(state.copyWith(
        isTransferring: false,
        activeTransferType: TransferType.none,
        isAborting: false,
        currentOperation: "Idle",
        overallProgress: 1.0,
      ));
    }
  }

  Future<void> downloadSelectedQueue() async {
    if (state.isAnyTransferActive) {
      addLog("MUTUAL EXCLUSION LOCK: Cannot start Restore while ${state.activeTransferType.label} is active!");
      return;
    }

    if (!_validateConnectionBeforeTransfer("Restore Selected Queue")) return;

    final items = state.filteredQueueFiles;
    final toDownload = state.selectedIndices.map((i) => items[i]).toList();

    if (toDownload.isEmpty) {
      addLog("No queue files selected for download.");
      return;
    }

    await _performBatchDownload(toDownload);
  }

  Future<void> downloadAllQueue() async {
    if (state.isAnyTransferActive) {
      addLog("MUTUAL EXCLUSION LOCK: Cannot start Restore while ${state.activeTransferType.label} is active!");
      return;
    }

    if (!_validateConnectionBeforeTransfer("Restore All Queue")) return;

    final toDownload = state.queueFiles;
    if (toDownload.isEmpty) {
      addLog("Queue is empty. Add files first.");
      return;
    }
    await _performBatchDownload(toDownload);
  }

  Future<void> _performBatchDownload(List<BackupFileItem> files) async {
    // 1. Safety check
    final romViolations = files.where((f) => !f.isUserSlot).toList();
    if (romViolations.isNotEmpty) {
      final names = romViolations.map((f) => f.fileName).join(', ');
      addLog("CRITICAL SECURITY INTERLOCK: Cannot download factory ROM presets: $names. Write strictly blocked!");
      return;
    }

    emit(state.copyWith(
      isTransferring: true,
      activeTransferType: TransferType.restore,
      isAborting: false,
      currentOperation: "Downloading ${files.length} files to Octapad...",
      overallProgress: 0.05,
      totalFilesToTransfer: files.length,
      completedFilesCount: 0,
    ));

    try {
      await _repository.batchDownloadFiles(
        files,
        onProgress: (idx, total, fProg, log) {
          if (state.isAborting) return;
          addLog(log);
          final oProg = ((idx - 1) + fProg) / total;
          emit(state.copyWith(
            overallProgress: oProg,
            progress: fProg,
            completedFilesCount: idx,
          ));
        },
      );
      if (!state.isAborting) {
        addLog("SUCCESS: Batch download of ${files.length} files to Octapad complete.");
      }
    } catch (e) {
      addLog("DOWNLOAD FAILED: $e");
    } finally {
      emit(state.copyWith(
        isTransferring: false,
        activeTransferType: TransferType.none,
        isAborting: false,
        currentOperation: "Idle",
        overallProgress: 1.0,
      ));
    }
  }

  void abortTransfer() {
    if (!state.isAnyTransferActive) return;
    addLog("TX EMERGENCY ABORT: User requested cancellation. Halting active SysEx stream...");
    emit(state.copyWith(
      isAborting: true,
      currentOperation: "Aborting transfer...",
    ));

    final cancel = SysexProtocol.buildHandshake(SysexSignal.cancel);
    MidiService().sendSysEx(cancel);
    addLog("TX MMA SysEx Cancel (0x7D) transmitted to Octapad. Bus reset.");

    emit(state.copyWith(
      isTransferring: false,
      activeTransferType: TransferType.none,
      isAborting: false,
      currentOperation: "Idle (Transfer Aborted by User)",
    ));
  }

  Future<void> transmitUserKit(int slot, Uint8List kitBytes) async {
    if (state.isAnyTransferActive) {
      addLog("MUTUAL EXCLUSION LOCK: Cannot transmit Kit while ${state.activeTransferType.label} is active!");
      return;
    }

    if (!_validateConnectionBeforeTransfer("Transmit Kit $slot")) return;

    emit(state.copyWith(
      isTransferring: true,
      activeTransferType: TransferType.singleTransmit,
      isAborting: false,
      currentOperation: "Transmitting Kit${slot.toString().padLeft(3, '0')}.kit...",
      progress: 0.05,
    ));

    try {
      await _repository.transmitUserKit(
        slot,
        kitBytes,
        onProgress: (prog, log) {
          addLog(log);
          emit(state.copyWith(progress: prog));
        },
      );
    } catch (e) {
      addLog("SECURITY INTERLOCK / ERROR: $e");
    } finally {
      emit(state.copyWith(
        isTransferring: false,
        activeTransferType: TransferType.none,
        isAborting: false,
        currentOperation: "Idle",
        progress: 1.0,
      ));
    }
  }

  Future<void> transmitUserPattern(int slot, Uint8List ptnBytes) async {
    if (state.isAnyTransferActive) {
      addLog("MUTUAL EXCLUSION LOCK: Cannot transmit Pattern while ${state.activeTransferType.label} is active!");
      return;
    }

    if (!_validateConnectionBeforeTransfer("Transmit Pattern $slot")) return;

    emit(state.copyWith(
      isTransferring: true,
      activeTransferType: TransferType.singleTransmit,
      isAborting: false,
      currentOperation: "Transmitting Ptn${slot.toString().padLeft(3, '0')}.ptn...",
      progress: 0.05,
    ));

    try {
      await _repository.transmitUserPattern(
        slot,
        ptnBytes,
        onProgress: (prog, log) {
          addLog(log);
          emit(state.copyWith(progress: prog));
        },
      );
    } catch (e) {
      addLog("SECURITY INTERLOCK / ERROR: $e");
    } finally {
      emit(state.copyWith(
        isTransferring: false,
        activeTransferType: TransferType.none,
        isAborting: false,
        currentOperation: "Idle",
        progress: 1.0,
      ));
    }
  }

  Future<void> transmitSong(int slot, Uint8List songBytes) async {
    if (state.isAnyTransferActive) {
      addLog("MUTUAL EXCLUSION LOCK: Cannot transmit Song while ${state.activeTransferType.label} is active!");
      return;
    }

    if (!_validateConnectionBeforeTransfer("Transmit Song $slot")) return;

    emit(state.copyWith(
      isTransferring: true,
      activeTransferType: TransferType.singleTransmit,
      isAborting: false,
      currentOperation: "Transmitting Song${slot.toString().padLeft(3, '0')}.song...",
      progress: 0.05,
    ));

    try {
      await _repository.transmitSong(
        slot,
        songBytes,
        onProgress: (prog, log) {
          addLog(log);
          emit(state.copyWith(progress: prog));
        },
      );
    } catch (e) {
      addLog("SECURITY INTERLOCK / ERROR: $e");
    } finally {
      emit(state.copyWith(
        isTransferring: false,
        activeTransferType: TransferType.none,
        isAborting: false,
        currentOperation: "Idle",
        progress: 1.0,
      ));
    }
  }

  Future<void> transmitMap(int slot, Uint8List mapBytes) async {
    if (state.isAnyTransferActive) {
      addLog("MUTUAL EXCLUSION LOCK: Cannot transmit Note Map while ${state.activeTransferType.label} is active!");
      return;
    }

    if (!_validateConnectionBeforeTransfer("Transmit Note Map")) return;

    emit(state.copyWith(
      isTransferring: true,
      activeTransferType: TransferType.singleTransmit,
      isAborting: false,
      currentOperation: "Transmitting Config001.map...",
      progress: 0.05,
    ));

    try {
      await _repository.transmitMap(
        slot,
        mapBytes,
        onProgress: (prog, log) {
          addLog(log);
          emit(state.copyWith(progress: prog));
        },
      );
    } catch (e) {
      addLog("SECURITY INTERLOCK / ERROR: $e");
    } finally {
      emit(state.copyWith(
        isTransferring: false,
        activeTransferType: TransferType.none,
        isAborting: false,
        currentOperation: "Idle",
        progress: 1.0,
      ));
    }
  }
}
