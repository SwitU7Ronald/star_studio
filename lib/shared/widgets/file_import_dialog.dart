import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class FileImportDialog extends StatefulWidget {
  final String title;
  final String extension; // e.g. '.kit', '.ptn', '.song', '.map'
  final String defaultDirectory;
  final void Function(Uint8List bytes, String fileName) onFileLoaded;

  const FileImportDialog({
    super.key,
    required this.title,
    required this.extension,
    required this.defaultDirectory,
    required this.onFileLoaded,
  });

  @override
  State<FileImportDialog> createState() => _FileImportDialogState();
}

class _FileImportDialogState extends State<FileImportDialog> {
  late TextEditingController _dirController;
  late TextEditingController _manualPathController;
  List<FileSystemEntity> _foundFiles = [];
  String? _selectedFilePath;

  @override
  void initState() {
    super.initState();
    _dirController = TextEditingController(text: widget.defaultDirectory);
    _manualPathController = TextEditingController();
    _scanDirectory();
  }

  @override
  void dispose() {
    _dirController.dispose();
    _manualPathController.dispose();
    super.dispose();
  }

  void _scanDirectory() {
    final dir = Directory(_dirController.text.trim());
    bool matchesExt(File f) {
      final p = f.path.toLowerCase();
      if (widget.extension.isEmpty || widget.extension == '.*') {
        return p.endsWith('.kit') || p.endsWith('.ptn') || p.endsWith('.song') || p.endsWith('.map');
      }
      return p.endsWith(widget.extension.toLowerCase());
    }

    if (dir.existsSync()) {
      setState(() {
        _foundFiles = dir
            .listSync(recursive: true)
            .whereType<File>()
            .where(matchesExt)
            .toList();
      });
    } else {
      // Check parent or backup folder
      final backupDir = Directory("Backup/");
      if (backupDir.existsSync()) {
        setState(() {
          _foundFiles = backupDir
              .listSync(recursive: true)
              .whereType<File>()
              .where(matchesExt)
              .toList();
        });
      } else {
        setState(() {
          _foundFiles = [];
        });
      }
    }
  }

  void _importSelected() {
    final path = _selectedFilePath ?? _manualPathController.text.trim();
    if (path.isEmpty) return;

    final file = File(path);
    if (!file.existsSync()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: File not found: $path")),
      );
      return;
    }

    final bytes = file.readAsBytesSync();
    final fileName = file.uri.pathSegments.last;
    widget.onFileLoaded(bytes, fileName);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.folder_open, color: AppTheme.primaryCyan, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        widget.title,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, letterSpacing: 0.8),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Directory Search Row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _dirController,
                      decoration: InputDecoration(
                        isDense: true,
                        labelText: "SCAN FOLDER",
                        hintText: widget.defaultDirectory,
                        prefixIcon: const Icon(Icons.search, size: 18),
                      ),
                      onSubmitted: (_) => _scanDirectory(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.surfaceLight),
                    onPressed: _scanDirectory,
                    child: const Text("Scan", style: TextStyle(fontSize: 12)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Found Files List
              const Text(
                "SELECT FILE TO INSPECT & EDIT:",
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 6),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.background,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: _foundFiles.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.insert_drive_file_outlined, color: AppTheme.textSecondary, size: 36),
                                const SizedBox(height: 8),
                                Text(
                                  "No *${widget.extension} files found in folder.",
                                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  "Enter direct file path below or copy files into the folder.",
                                  style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.separated(
                          itemCount: _foundFiles.length,
                          separatorBuilder: (_, __) => const Divider(height: 1, color: AppTheme.border),
                          itemBuilder: (context, idx) {
                            final f = _foundFiles[idx] as File;
                            final name = f.uri.pathSegments.last;
                            final size = f.lengthSync();
                            final isSelected = _selectedFilePath == f.path;

                            return ListTile(
                              dense: true,
                              selected: isSelected,
                              selectedTileColor: AppTheme.primaryCyan.withValues(alpha: 0.1),
                              leading: const Icon(Icons.music_note, color: AppTheme.primaryCyan, size: 20),
                              title: Text(
                                name,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5,
                                  fontFamily: 'monospace',
                                  color: isSelected ? AppTheme.primaryCyan : AppTheme.textPrimary,
                                ),
                              ),
                              subtitle: Text(
                                "${f.path} • $size Bytes",
                                style: const TextStyle(fontSize: 10.5, color: AppTheme.textSecondary),
                              ),
                              trailing: isSelected
                                  ? const Icon(Icons.check_circle, color: AppTheme.primaryCyan, size: 18)
                                  : null,
                              onTap: () {
                                setState(() {
                                  _selectedFilePath = f.path;
                                  _manualPathController.text = f.path;
                                });
                              },
                            );
                          },
                        ),
                ),
              ),

              const SizedBox(height: 12),

              // Manual File Path Entry
              TextField(
                controller: _manualPathController,
                decoration: InputDecoration(
                  isDense: true,
                  labelText: "FILE PATH",
                  hintText: "Enter path to *${widget.extension} file",
                  prefixIcon: const Icon(Icons.insert_drive_file, size: 18),
                ),
              ),

              const SizedBox(height: 14),

              // Action Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text("Cancel"),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.accentEmerald,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    icon: const Icon(Icons.file_open, size: 16),
                    label: const Text(
                      "IMPORT & INSPECT IN EDITOR",
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                    ),
                    onPressed: _importSelected,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
