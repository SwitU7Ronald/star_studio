import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/file_import_dialog.dart';
import '../../kit_editor/cubit/kit_cubit.dart';
import '../../kit_editor/models/kit_model.dart';
import '../../note_mapping/cubit/mapping_cubit.dart';
import '../../sequencer/cubit/sequencer_cubit.dart';
import '../../sequencer/models/pattern_model.dart';
import '../../shell/presentation/home_screen.dart';
import '../../song_arranger/cubit/song_cubit.dart';
import '../../song_arranger/models/song_model.dart';
import '../cubit/backup_cubit.dart';
import '../cubit/backup_state.dart';
import '../models/backup_file_item.dart';
import '../models/backup_metadata.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<BackupCubit, BackupState>(
      listener: (context, state) {
        if (state.activeTab == 2) {
          _scrollToBottom();
        }
      },
      builder: (context, state) {
        final cubit = context.read<BackupCubit>();

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Hardware Firmware Protection Banner
              _buildSafeguardBanner(context, state),

              const SizedBox(height: 10),

              // 2. Primary Action Bar
              _buildPrimaryActionBar(context, cubit, state),

              if (state.latestMetadata != null) ...[
                const SizedBox(height: 8),
                _buildLatestMetadataCard(state.latestMetadata!),
              ],

              const SizedBox(height: 10),

              // 3. Category Filter Chips & View Tabs
              _buildFilterAndTabsBar(context, cubit, state),

              const SizedBox(height: 8),

              // Progress Bar if Transferring
              if (state.isTransferring) ...[
                _buildTransferProgress(cubit, state),
                const SizedBox(height: 8),
              ],

              // 4. Main Tab Views
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildResidentFilesTab(context, cubit, state),
                    _buildQueueFilesTab(context, cubit, state),
                    _buildTerminalTab(context, cubit, state),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _openItemInEditor(BuildContext context, BackupFileItem file) {
    Uint8List? bytes;
    if (file.localPath != null && file.localPath!.isNotEmpty) {
      final f = File(file.localPath!);
      if (f.existsSync()) {
        try {
          bytes = f.readAsBytesSync();
        } catch (_) {}
      }
    }

    try {
      switch (file.fileType) {
        case BackupFileType.kit:
          if (bytes != null && bytes.isNotEmpty) {
            context.read<KitCubit>().importKitBytes(bytes);
          } else {
            context.read<KitCubit>().loadKit(KitModel.createDefault(
                  id: file.slotNumber,
                  name: "Kit${file.slotNumber.toString().padLeft(3, '0')}",
                ));
          }
          TabNavigation.switchIndex(context, 0);
          break;

        case BackupFileType.map:
          if (bytes != null && bytes.isNotEmpty) {
            context.read<MappingCubit>().importMapBytes(bytes);
          } else {
            context.read<MappingCubit>().loadPreset('pad20adv');
          }
          TabNavigation.switchIndex(context, 1);
          break;

        case BackupFileType.pattern:
          if (bytes != null && bytes.isNotEmpty) {
            context.read<SequencerCubit>().importPatternBytes(bytes);
          } else {
            context.read<SequencerCubit>().loadPattern(PatternModel.createDefault(
                  id: file.slotNumber,
                  name: "Ptn${file.slotNumber.toString().padLeft(3, '0')}",
                ));
          }
          TabNavigation.switchIndex(context, 2);
          break;

        case BackupFileType.song:
          if (bytes != null && bytes.isNotEmpty) {
            context.read<SongCubit>().importSongBytes(bytes);
          } else {
            context.read<SongCubit>().loadSong(SongModel.createDefault(
                  id: file.slotNumber,
                  name: "Song${file.slotNumber.toString().padLeft(3, '0')}",
                ));
          }
          TabNavigation.switchIndex(context, 3);
          break;

        case BackupFileType.all:
          break;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Opened ${file.fileName} in Editor!"),
          backgroundColor: AppTheme.accentEmerald,
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Could not open ${file.fileName}: $e"),
          backgroundColor: AppTheme.accentRose,
        ),
      );
    }
  }

  Widget _buildSafeguardBanner(BuildContext context, BackupState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.primaryCyan.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.primaryCyan.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.shield_outlined, color: AppTheme.primaryCyan, size: 24),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "HARDWARE SAFEGUARD ACTIVE • ZERO RISK TO OCTAPAD",
                  style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryCyan, fontSize: 12.5),
                ),
                SizedBox(height: 2),
                Text(
                  "Factory ROM Slots (Kit001-050, Ptn001-050) are write-locked. "
                  "Downloads are strictly confined to User Flash (Kit051-100, Ptn051-100, Songs, Maps).",
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.accentEmerald.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppTheme.accentEmerald.withValues(alpha: 0.5)),
            ),
            child: const Text(
              "MEDELI VID: 0A67",
              style: TextStyle(color: AppTheme.accentEmerald, fontSize: 11, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryActionBar(BuildContext context, BackupCubit cubit, BackupState state) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentEmerald,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            icon: const Icon(Icons.cloud_download, size: 16, color: Colors.black),
            label: const Text(
              "BACKUP EVERYTHING (OCTAPAD → PC)",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            onPressed: state.isAnyTransferActive
                ? null
                : () async {
                    final now = DateTime.now();
                    final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
                    final defaultTitle = "Rockstar PAD20 Full Backup - $dateStr";
                    final totalCount = state.residentFiles.isNotEmpty ? state.residentFiles.length : 301;
                    final details = await _promptForBackupDetails(context, fileCount: totalCount, defaultTitle: defaultTitle);
                    if (details != null && context.mounted) {
                      cubit.backupAllFiles(
                        title: details['title']!,
                        description: details['description']!,
                      );
                    }
                  },
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryCyan,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            icon: const Icon(Icons.cloud_upload, size: 16, color: Colors.black),
            label: const Text(
              "DOWNLOAD ALL QUEUE (PC → OCTAPAD)",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black),
            ),
            onPressed: state.isAnyTransferActive || state.queueFiles.isEmpty ? null : () => cubit.downloadAllQueue(),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            icon: const Icon(Icons.sync, size: 16),
            label: const Text("Ping Device", style: TextStyle(fontSize: 12)),
            onPressed: state.isAnyTransferActive ? null : () => cubit.sendPing(),
          ),
          const Spacer(),
          Text(
            "Target: ${state.targetBackupFolder}",
            style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestMetadataCard(BackupMetadata meta) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.accentEmerald.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppTheme.accentEmerald.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bookmark_added, color: AppTheme.accentEmerald, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      meta.title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.accentEmerald),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        "${meta.totalFiles} Files Backed Up",
                        style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                ),
                if (meta.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    meta.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                  ),
                ],
              ],
            ),
          ),
          const Text(
            "backup_manifest.json saved",
            style: TextStyle(fontSize: 10.5, color: AppTheme.accentEmerald, fontFamily: 'monospace'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterAndTabsBar(BuildContext context, BackupCubit cubit, BackupState state) {
    return Row(
      children: [
        // Category Filter Chips
        Wrap(
          spacing: 6,
          children: BackupFileType.values.map((type) {
            final isSelected = state.selectedFilter == type;
            String label = type.name.toUpperCase();
            if (type == BackupFileType.kit) label = "KITS";
            if (type == BackupFileType.pattern) label = "PATTERNS";
            if (type == BackupFileType.song) label = "SONGS";
            if (type == BackupFileType.map) label = "MAPS";

            return ChoiceChip(
              label: Text(label, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
              selected: isSelected,
              selectedColor: AppTheme.primaryCyan,
              backgroundColor: AppTheme.surface,
              labelStyle: TextStyle(color: isSelected ? Colors.black : AppTheme.textPrimary),
              onSelected: (_) => cubit.setFilter(type),
            );
          }).toList(),
        ),

        const Spacer(),

        // Tab Switcher
        Container(
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.border),
          ),
          child: TabBar(
            controller: _tabController,
            isScrollable: true,
            indicatorColor: AppTheme.primaryCyan,
            labelColor: AppTheme.primaryCyan,
            unselectedLabelColor: AppTheme.textSecondary,
            labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            onTap: (idx) => cubit.setActiveTab(idx),
            tabs: [
              Tab(text: "OCTAPAD BACKUP (${state.filteredResidentFiles.length})"),
              Tab(text: "RESTORE QUEUE (${state.filteredQueueFiles.length})"),
              const Tab(text: "LIVE TERMINAL"),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransferProgress(BackupCubit cubit, BackupState state) {
    String headerTitle = "TRANSFER IN PROGRESS";
    String lockWarning = "Mutual exclusion lock active: All other SysEx operations are blocked.";
    Color headerColor = AppTheme.accentEmerald;
    IconData headerIcon = Icons.sync;

    if (state.isBackupActive) {
      headerTitle = "BACKUP IN PROGRESS (OCTAPAD → PC)";
      lockWarning = "Restore & single-file hardware transmissions are strictly locked to prevent SysEx collisions.";
      headerColor = AppTheme.accentEmerald;
      headerIcon = Icons.cloud_download;
    } else if (state.isRestoreActive) {
      headerTitle = "RESTORE IN PROGRESS (PC → OCTAPAD)";
      lockWarning = "Backup & single-file hardware transmissions are strictly locked to protect User Flash.";
      headerColor = AppTheme.primaryCyan;
      headerIcon = Icons.cloud_upload;
    } else if (state.isSingleTransmitActive) {
      headerTitle = "TRANSMITTING FILE TO HARDWARE (PC → OCTAPAD)";
      lockWarning = "Bulk transfers and queue operations are locked while transmission is in flight.";
      headerColor = AppTheme.accentAmber;
      headerIcon = Icons.send_to_mobile;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: headerColor.withValues(alpha: 0.6)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(headerIcon, color: headerColor, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headerTitle,
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: headerColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      lockWarning,
                      style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.accentRose,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.cancel_outlined, size: 16),
                label: Text(
                  state.isAborting ? "ABORTING..." : "ABORT TRANSFER",
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                ),
                onPressed: state.isAborting ? null : () => cubit.abortTransfer(),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                state.currentOperation,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: headerColor),
              ),
              Text(
                "${(state.overallProgress * 100).toInt()}% Overall",
                style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontFamily: 'monospace'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: state.overallProgress,
            backgroundColor: AppTheme.surfaceLight,
            valueColor: AlwaysStoppedAnimation<Color>(headerColor),
          ),
        ],
      ),
    );
  }

  // TAB 1: Octapad Hardware Files (Backup / Upload)
  Widget _buildResidentFilesTab(BuildContext context, BackupCubit cubit, BackupState state) {
    final files = state.filteredResidentFiles;

    return Column(
      children: [
        // Action row
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh, size: 14),
                label: const Text("Get Info / Refresh", style: TextStyle(fontSize: 11)),
                onPressed: state.isAnyTransferActive ? null : () => cubit.queryResidentFiles(),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.file_upload, size: 14),
                label: Text("Upload Selected to PC (${state.selectedIndices.length})", style: const TextStyle(fontSize: 11)),
                onPressed: state.selectedIndices.isEmpty || state.isAnyTransferActive
                    ? null
                    : () async {
                        final count = state.selectedIndices.length;
                        final now = DateTime.now();
                        final dateStr = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
                        final defaultTitle = "Rockstar PAD20 Custom Backup ($count Files) - $dateStr";
                        final details = await _promptForBackupDetails(context, fileCount: count, defaultTitle: defaultTitle);
                        if (details != null && context.mounted) {
                          cubit.backupSelectedFiles(
                            title: details['title']!,
                            description: details['description']!,
                          );
                        }
                      },
              ),
              const Spacer(),
              TextButton(
                onPressed: state.isAnyTransferActive ? null : () => cubit.selectAll(state.selectedIndices.length != files.length),
                child: Text(
                  state.selectedIndices.length == files.length ? "Deselect All" : "Select All",
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ),

        // Data Table
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.border),
            ),
            child: ListView.separated(
              itemCount: files.length,
              separatorBuilder: (_, __) => const Divider(height: 1, color: AppTheme.border),
              itemBuilder: (context, idx) {
                final file = files[idx];
                final isSelected = state.selectedIndices.contains(idx);

                return ListTile(
                  dense: true,
                  leading: Checkbox(
                    value: isSelected,
                    activeColor: AppTheme.primaryCyan,
                    onChanged: state.isAnyTransferActive ? null : (_) => cubit.toggleIndexSelection(idx),
                  ),
                  title: Row(
                    children: [
                      Text(
                        file.fileName,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'monospace'),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          file.typeLabel,
                          style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                        ),
                      ),
                    ],
                  ),
                  subtitle: Text(
                    "Slot: ${file.slotNumber.toString().padLeft(3, '0')} • Size: ${file.fileSizeBytes} Bytes",
                    style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: file.isUserSlot
                              ? AppTheme.accentEmerald.withValues(alpha: 0.15)
                              : AppTheme.primaryCyan.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: file.isUserSlot
                                ? AppTheme.accentEmerald.withValues(alpha: 0.4)
                                : AppTheme.primaryCyan.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Text(
                          file.isUserSlot ? "USER FLASH (BACKUP READY)" : "FACTORY ROM (READ ONLY)",
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: file.isUserSlot ? AppTheme.accentEmerald : AppTheme.primaryCyan,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          foregroundColor: state.isAnyTransferActive ? AppTheme.textSecondary : AppTheme.primaryCyan,
                          side: BorderSide(color: state.isAnyTransferActive ? AppTheme.border : AppTheme.primaryCyan),
                        ),
                        icon: const Icon(Icons.edit_note_rounded, size: 16),
                        label: const Text("Open in Editor", style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                        onPressed: state.isAnyTransferActive ? null : () => _openItemInEditor(context, file),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  // TAB 2: PC Local Queue (Restore / Download)
  Widget _buildQueueFilesTab(BuildContext context, BackupCubit cubit, BackupState state) {
    final files = state.filteredQueueFiles;

    return Column(
      children: [
        // Action row
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.add, size: 14),
                label: const Text("Add Sample Kit", style: TextStyle(fontSize: 11)),
                onPressed: state.isAnyTransferActive
                    ? null
                    : () {
                        // Add default sample user kit to queue
                        cubit.addFilesToQueue([AppConstants.sampleUserKitPath]);
                      },
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.file_open_outlined, size: 14),
                label: const Text("Add Files from Disk...", style: TextStyle(fontSize: 11)),
                onPressed: state.isAnyTransferActive
                    ? null
                    : () {
                        showDialog(
                          context: context,
                          builder: (ctx) => FileImportDialog(
                            title: "ADD FILE TO RESTORE QUEUE (.KIT, .PTN, .SONG, .MAP)",
                            extension: "",
                            defaultDirectory: AppConstants.rootUploadDirectory,
                            onFileLoaded: (bytes, fileName) {
                              final dir = Directory(AppConstants.queuedDirectory);
                              if (!dir.existsSync()) dir.createSync(recursive: true);
                              final path = "${dir.path}/$fileName";
                              File(path).writeAsBytesSync(bytes);
                              cubit.addFilesToQueue([path]);
                            },
                          ),
                        );
                      },
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.download, size: 14),
                label: Text("Download Selected (${state.selectedIndices.length})", style: const TextStyle(fontSize: 11)),
                onPressed: state.selectedIndices.isEmpty || state.isAnyTransferActive ? null : () => cubit.downloadSelectedQueue(),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                icon: const Icon(Icons.delete_sweep, size: 14, color: AppTheme.accentRose),
                label: const Text("Clear Queue", style: TextStyle(fontSize: 11, color: AppTheme.accentRose)),
                onPressed: state.isAnyTransferActive ? null : () => cubit.clearQueue(),
              ),
              const Spacer(),
              TextButton(
                onPressed: state.isAnyTransferActive ? null : () => cubit.selectAll(state.selectedIndices.length != files.length),
                child: Text(
                  state.selectedIndices.length == files.length ? "Deselect All" : "Select All",
                  style: const TextStyle(fontSize: 11),
                ),
              ),
            ],
          ),
        ),

        // Queue Data Table
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: AppTheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.border),
            ),
            child: files.isEmpty
                ? const Center(
                    child: Text(
                      "Queue is empty. Use 'Add Sample Kit' or copy .kit/.ptn/.song files into Upload/ to restore.",
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                    ),
                  )
                : ListView.separated(
                    itemCount: files.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, color: AppTheme.border),
                    itemBuilder: (context, idx) {
                      final file = files[idx];
                      final isSelected = state.selectedIndices.contains(idx);

                      return ListTile(
                        dense: true,
                        leading: Checkbox(
                          value: isSelected,
                          activeColor: AppTheme.primaryCyan,
                          onChanged: state.isAnyTransferActive ? null : (_) => cubit.toggleIndexSelection(idx),
                        ),
                        title: Row(
                          children: [
                            Text(
                              file.fileName,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, fontFamily: 'monospace'),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              "-> Target Slot: ${file.slotNumber.toString().padLeft(3, '0')}",
                              style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                        subtitle: Text(
                          "Path: ${file.localPath ?? 'Generated in RAM'} • Size: ${file.fileSizeBytes} B",
                          style: const TextStyle(fontSize: 10.5, color: AppTheme.textSecondary),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: file.isUserSlot
                                    ? AppTheme.accentEmerald.withValues(alpha: 0.15)
                                    : AppTheme.accentRose.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: file.isUserSlot
                                      ? AppTheme.accentEmerald.withValues(alpha: 0.4)
                                      : AppTheme.accentRose.withValues(alpha: 0.4),
                                ),
                              ),
                              child: Text(
                                file.isUserSlot ? "SAFE USER FLASH" : "ROM WRITE BLOCKED",
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: file.isUserSlot ? AppTheme.accentEmerald : AppTheme.accentRose,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                foregroundColor: state.isAnyTransferActive ? AppTheme.textSecondary : AppTheme.primaryCyan,
                                side: BorderSide(color: state.isAnyTransferActive ? AppTheme.border : AppTheme.primaryCyan),
                              ),
                              icon: const Icon(Icons.edit_note_rounded, size: 16),
                              label: const Text("Open in Editor", style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold)),
                              onPressed: state.isAnyTransferActive ? null : () => _openItemInEditor(context, file),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              icon: const Icon(Icons.close, size: 16, color: AppTheme.textSecondary),
                              tooltip: "Remove from queue",
                              onPressed: state.isAnyTransferActive ? null : () => cubit.removeFromQueue(idx),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  // TAB 3: Live SysEx Terminal
  Widget _buildTerminalTab(BuildContext context, BackupCubit cubit, BackupState state) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "SYS-EX REALTIME DIAGNOSTIC MONITOR",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textSecondary),
              ),
              TextButton.icon(
                icon: const Icon(Icons.clear_all, size: 14),
                label: const Text("Clear Log", style: TextStyle(fontSize: 11)),
                onPressed: () => cubit.clearLog(),
              ),
            ],
          ),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.border),
            ),
            child: ListView.builder(
              controller: _scrollController,
              itemCount: state.logMessages.length,
              itemBuilder: (context, idx) {
                final log = state.logMessages[idx];
                Color col = AppTheme.textSecondary;
                if (log.contains("TX")) col = AppTheme.primaryCyan;
                if (log.contains("RX")) col = AppTheme.accentEmerald;
                if (log.contains("SECURITY") || log.contains("Error") || log.contains("FAILED") || log.contains("CRITICAL")) {
                  col = AppTheme.accentRose;
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    log,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: col,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  Future<Map<String, String>?> _promptForBackupDetails(
    BuildContext context, {
    required int fileCount,
    required String defaultTitle,
  }) async {
    final titleController = TextEditingController(text: defaultTitle);
    final descController = TextEditingController();

    return showDialog<Map<String, String>>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: AppTheme.border),
          ),
          title: const Row(
            children: [
              Icon(Icons.save_as, color: AppTheme.accentEmerald, size: 22),
              SizedBox(width: 10),
              Text(
                "CREATE BACKUP ARCHIVE",
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentEmerald.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.accentEmerald.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, size: 18, color: AppTheme.accentEmerald),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Backing up $fileCount files from Rockstar PAD20 PRO ADVANCED. "
                          "A dedicated folder and metadata manifest (backup_manifest.json) will be created.",
                          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                const Text("Backup Title", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                const SizedBox(height: 4),
                TextField(
                  controller: titleController,
                  autofocus: true,
                  decoration: const InputDecoration(
                    isDense: true,
                    hintText: "e.g. Garba Live 2026, Studio Session Diwali",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                const Text("Description & Notes (Optional)", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                const SizedBox(height: 4),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    isDense: true,
                    hintText: "e.g. Tuned Dhol, Dholak, Tabla, Keertan rhythm grooves and live stage song arrangements.",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(null),
              child: const Text("Cancel"),
            ),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.accentEmerald,
                foregroundColor: Colors.black,
              ),
              icon: const Icon(Icons.check, size: 16),
              label: const Text("Start Backup", style: TextStyle(fontWeight: FontWeight.bold)),
              onPressed: () {
                final title = titleController.text.trim();
                final desc = descController.text.trim();
                Navigator.of(ctx).pop({
                  'title': title.isNotEmpty ? title : defaultTitle,
                  'description': desc,
                });
              },
            ),
          ],
        );
      },
    );
  }
}
