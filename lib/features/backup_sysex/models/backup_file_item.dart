import 'package:equatable/equatable.dart';

enum BackupFileType {
  all,
  kit,
  pattern,
  song,
  map,
}

enum TransferStatus {
  idle,
  queued,
  transferring,
  completed,
  error,
}

class BackupFileItem extends Equatable {
  final String fileName;
  final BackupFileType fileType;
  final int slotNumber;
  final int fileSizeBytes;
  final bool isUserSlot;
  final String? localPath;
  final bool isResidentOnDevice;
  final TransferStatus transferStatus;
  final String? errorMessage;

  const BackupFileItem({
    required this.fileName,
    required this.fileType,
    required this.slotNumber,
    required this.fileSizeBytes,
    required this.isUserSlot,
    this.localPath,
    this.isResidentOnDevice = false,
    this.transferStatus = TransferStatus.idle,
    this.errorMessage,
  });

  bool get isRomProtected => !isUserSlot;

  String get typeLabel {
    switch (fileType) {
      case BackupFileType.kit:
        return 'Drum Kit';
      case BackupFileType.pattern:
        return 'Pattern';
      case BackupFileType.song:
        return 'Song';
      case BackupFileType.map:
        return 'Note Map';
      case BackupFileType.all:
        return 'All';
    }
  }

  BackupFileItem copyWith({
    String? fileName,
    BackupFileType? fileType,
    int? slotNumber,
    int? fileSizeBytes,
    bool? isUserSlot,
    String? localPath,
    bool? isResidentOnDevice,
    TransferStatus? transferStatus,
    String? errorMessage,
  }) {
    return BackupFileItem(
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      slotNumber: slotNumber ?? this.slotNumber,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      isUserSlot: isUserSlot ?? this.isUserSlot,
      localPath: localPath ?? this.localPath,
      isResidentOnDevice: isResidentOnDevice ?? this.isResidentOnDevice,
      transferStatus: transferStatus ?? this.transferStatus,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
        fileName,
        fileType,
        slotNumber,
        fileSizeBytes,
        isUserSlot,
        localPath,
        isResidentOnDevice,
        transferStatus,
        errorMessage,
      ];
}

