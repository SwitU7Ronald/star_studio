import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/theme/app_theme.dart';
import '../../features/backup_sysex/cubit/backup_cubit.dart';

class FileExportDialog extends StatefulWidget {
  final String title;
  final String defaultFileName;
  final String defaultDirectory;
  final Uint8List fileBytes;
  final VoidCallback? onSendToHardware;

  const FileExportDialog({
    super.key,
    required this.title,
    required this.defaultFileName,
    required this.defaultDirectory,
    required this.fileBytes,
    this.onSendToHardware,
  });

  @override
  State<FileExportDialog> createState() => _FileExportDialogState();
}

class _FileExportDialogState extends State<FileExportDialog> {
  late TextEditingController _fileNameController;
  late TextEditingController _dirController;

  @override
  void initState() {
    super.initState();
    _fileNameController = TextEditingController(text: widget.defaultFileName);
    _dirController = TextEditingController(text: widget.defaultDirectory);
  }

  @override
  void dispose() {
    _fileNameController.dispose();
    _dirController.dispose();
    super.dispose();
  }

  void _saveFile() {
    final dirPath = _dirController.text.trim();
    final fileName = _fileNameController.text.trim();
    if (fileName.isEmpty) return;

    final dir = Directory(dirPath);
    if (!dir.existsSync()) {
      dir.createSync(recursive: true);
    }

    final outPath = '${dir.path}/$fileName'.replaceAll('//', '/');
    final file = File(outPath);
    file.writeAsBytesSync(widget.fileBytes);

    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Saved $fileName (${widget.fileBytes.length} bytes) to $outPath"),
        backgroundColor: AppTheme.accentEmerald,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isTransferActive = false;
    String transferReason = "";
    try {
      final backupState = context.watch<BackupCubit>().state;
      if (backupState.isAnyTransferActive) {
        isTransferActive = true;
        if (backupState.isBackupActive) {
          transferReason = "Backup dump is actively executing.";
        } else if (backupState.isRestoreActive) {
          transferReason = "Restore queue download is actively executing.";
        } else {
          transferReason = "Another hardware transfer is active.";
        }
      }
    } catch (_) {}

    return AlertDialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.border),
      ),
      title: Row(
        children: [
          const Icon(Icons.save_outlined, color: AppTheme.primaryCyan, size: 22),
          const SizedBox(width: 8),
          Text(
            widget.title,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.primaryCyan.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.primaryCyan.withValues(alpha: 0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 18, color: AppTheme.primaryCyan),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      "Payload size: ${widget.fileBytes.length} Bytes • Bit-exact standard format.",
                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            if (isTransferActive) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.accentRose.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.accentRose.withValues(alpha: 0.4)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lock_clock, size: 16, color: AppTheme.accentRose),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Hardware transmission locked: $transferReason Direct transmit is paused to prevent packet collisions.",
                        style: const TextStyle(fontSize: 11, color: AppTheme.accentRose),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Text("File Name", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
            const SizedBox(height: 4),
            TextField(
              controller: _fileNameController,
              decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            const Text("Save Folder", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
            const SizedBox(height: 4),
            TextField(
              controller: _dirController,
              decoration: const InputDecoration(isDense: true, border: OutlineInputBorder()),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Cancel"),
        ),
        if (widget.onSendToHardware != null)
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: isTransferActive ? AppTheme.textSecondary : AppTheme.primaryCyan,
              side: BorderSide(color: isTransferActive ? AppTheme.border : AppTheme.primaryCyan),
            ),
            icon: const Icon(Icons.send_to_mobile, size: 16),
            label: const Text("Transmit to Pad"),
            onPressed: isTransferActive
                ? null
                : () {
                    Navigator.of(context).pop();
                    widget.onSendToHardware!();
                  },
          ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentEmerald,
            foregroundColor: Colors.black,
          ),
          icon: const Icon(Icons.download, size: 16),
          label: const Text("Save to PC", style: TextStyle(fontWeight: FontWeight.bold)),
          onPressed: _saveFile,
        ),
      ],
    );
  }
}

