import 'package:equatable/equatable.dart';
import '../models/backup_file_item.dart';
import '../models/backup_metadata.dart';

enum TransferType {
  none("Idle"),
  backup("Backup (Octapad → PC)"),
  restore("Restore (PC → Octapad)"),
  singleTransmit("Single File Transmit");

  final String label;
  const TransferType(this.label);
}

class BackupState extends Equatable {
  final bool isTransferring;
  final TransferType activeTransferType;
  final bool isAborting;
  final double progress;
  final double overallProgress;
  final String currentOperation;
  final List<String> logMessages;
  final bool hardwareSafeguardVerified;

  final List<BackupFileItem> residentFiles;
  final List<BackupFileItem> queueFiles;
  final BackupFileType selectedFilter;
  final Set<int> selectedIndices;
  final String targetBackupFolder;
  final bool isCoverOrg;
  final int activeTab; // 0 = Octapad Backup (Upload), 1 = PC Queue (Download), 2 = SysEx Terminal

  final int consecutiveErrors;
  final int totalFilesToTransfer;
  final int completedFilesCount;
  final BackupMetadata? latestMetadata;

  const BackupState({
    this.isTransferring = false,
    this.activeTransferType = TransferType.none,
    this.isAborting = false,
    this.progress = 0.0,
    this.overallProgress = 0.0,
    this.currentOperation = "Idle",
    this.logMessages = const [],
    this.hardwareSafeguardVerified = true,
    this.residentFiles = const [],
    this.queueFiles = const [],
    this.selectedFilter = BackupFileType.all,
    this.selectedIndices = const {},
    this.targetBackupFolder = "Backup/",
    this.isCoverOrg = false,
    this.activeTab = 0,
    this.consecutiveErrors = 0,
    this.totalFilesToTransfer = 0,
    this.completedFilesCount = 0,
    this.latestMetadata,
  });

  bool get isBackupActive => activeTransferType == TransferType.backup;
  bool get isRestoreActive => activeTransferType == TransferType.restore;
  bool get isSingleTransmitActive => activeTransferType == TransferType.singleTransmit;
  bool get isAnyTransferActive => activeTransferType != TransferType.none || isTransferring;

  List<BackupFileItem> get filteredResidentFiles {
    if (selectedFilter == BackupFileType.all) return residentFiles;
    return residentFiles.where((f) => f.fileType == selectedFilter).toList();
  }

  List<BackupFileItem> get filteredQueueFiles {
    if (selectedFilter == BackupFileType.all) return queueFiles;
    return queueFiles.where((f) => f.fileType == selectedFilter).toList();
  }

  BackupState copyWith({
    bool? isTransferring,
    TransferType? activeTransferType,
    bool? isAborting,
    double? progress,
    double? overallProgress,
    String? currentOperation,
    List<String>? logMessages,
    bool? hardwareSafeguardVerified,
    List<BackupFileItem>? residentFiles,
    List<BackupFileItem>? queueFiles,
    BackupFileType? selectedFilter,
    Set<int>? selectedIndices,
    String? targetBackupFolder,
    bool? isCoverOrg,
    int? activeTab,
    int? consecutiveErrors,
    int? totalFilesToTransfer,
    int? completedFilesCount,
    BackupMetadata? latestMetadata,
  }) {
    return BackupState(
      isTransferring: isTransferring ?? this.isTransferring,
      activeTransferType: activeTransferType ?? this.activeTransferType,
      isAborting: isAborting ?? this.isAborting,
      progress: progress ?? this.progress,
      overallProgress: overallProgress ?? this.overallProgress,
      currentOperation: currentOperation ?? this.currentOperation,
      logMessages: logMessages ?? this.logMessages,
      hardwareSafeguardVerified: hardwareSafeguardVerified ?? this.hardwareSafeguardVerified,
      residentFiles: residentFiles ?? this.residentFiles,
      queueFiles: queueFiles ?? this.queueFiles,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      selectedIndices: selectedIndices ?? this.selectedIndices,
      targetBackupFolder: targetBackupFolder ?? this.targetBackupFolder,
      isCoverOrg: isCoverOrg ?? this.isCoverOrg,
      activeTab: activeTab ?? this.activeTab,
      consecutiveErrors: consecutiveErrors ?? this.consecutiveErrors,
      totalFilesToTransfer: totalFilesToTransfer ?? this.totalFilesToTransfer,
      completedFilesCount: completedFilesCount ?? this.completedFilesCount,
      latestMetadata: latestMetadata ?? this.latestMetadata,
    );
  }

  @override
  List<Object?> get props => [
        isTransferring,
        activeTransferType,
        isAborting,
        progress,
        overallProgress,
        currentOperation,
        logMessages,
        hardwareSafeguardVerified,
        residentFiles,
        queueFiles,
        selectedFilter,
        selectedIndices,
        targetBackupFolder,
        isCoverOrg,
        activeTab,
        consecutiveErrors,
        totalFilesToTransfer,
        completedFilesCount,
        latestMetadata,
      ];
}
