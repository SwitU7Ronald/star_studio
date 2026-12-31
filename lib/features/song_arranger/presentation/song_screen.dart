import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/file_export_dialog.dart';
import '../../../shared/widgets/file_import_dialog.dart';
import '../../backup_sysex/cubit/backup_cubit.dart';
import '../cubit/song_cubit.dart';
import '../cubit/song_state.dart';
import '../models/song_model.dart';

class SongScreen extends StatelessWidget {
  const SongScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SongCubit, SongState>(
      listener: (context, state) {
        if (state.statusMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.statusMessage!),
              duration: const Duration(seconds: 1),
              backgroundColor: AppTheme.surfaceLight,
            ),
          );
        }
      },
      builder: (context, state) {
        final cubit = context.read<SongCubit>();
        final steps = state.currentSong.steps;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Action Strip with Hardware Naming & Import/Export
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.queue_music, color: AppTheme.primaryCyan, size: 20),
                    const SizedBox(width: 8),

                    // [SONG NO] Dropdown
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            "SONG NO: ",
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.textSecondary,
                              letterSpacing: 0.5,
                            ),
                          ),
                          DropdownButton<int>(
                            value: state.currentSong.id,
                            dropdownColor: AppTheme.surfaceLight,
                            underline: const SizedBox(),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.primaryCyan),
                            items: List.generate(100, (i) {
                              final id = i + 1;
                              return DropdownMenuItem(
                                value: id,
                                child: Text("SONG ${id.toString().padLeft(3, '0')}"),
                              );
                            }),
                            onChanged: (val) {
                              if (val != null) {
                                cubit.loadSong(state.currentSong.copyWith(id: val));
                              }
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(width: 12),

                    // [SONG NAME] Field
                    SizedBox(
                      width: 140,
                      child: TextFormField(
                        initialValue: state.currentSong.name,
                        key: ValueKey("song_name_${state.currentSong.id}_${state.currentSong.name}"),
                        maxLength: 8,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                        decoration: const InputDecoration(
                          labelText: "SONG NAME",
                          labelStyle: TextStyle(fontSize: 10, color: AppTheme.textSecondary),
                          counterText: "",
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                        ),
                        onFieldSubmitted: (v) => cubit.updateSongName(v.trim()),
                      ),
                    ),

                    const SizedBox(width: 12),

                    // + Add Step
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        backgroundColor: AppTheme.primaryCyan,
                        foregroundColor: Colors.black,
                      ),
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text("+ ADD STEP", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      onPressed: () => cubit.addStep(),
                    ),

                    const SizedBox(width: 8),

                    // Clear All
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8)),
                      onPressed: steps.isNotEmpty ? () => cubit.clearAllSteps() : null,
                      child: const Text("CLEAR ALL", style: TextStyle(fontSize: 11)),
                    ),

                    const SizedBox(width: 12),

                    // Hardware Step Limit Counter Badge (Limit <= 128)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: steps.length >= 120
                            ? AppTheme.accentRose.withValues(alpha: 0.2)
                            : (steps.length >= 96
                                ? AppTheme.accentAmber.withValues(alpha: 0.2)
                                : AppTheme.surfaceLight),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: steps.length >= 120
                              ? AppTheme.accentRose
                              : (steps.length >= 96
                                  ? AppTheme.accentAmber
                                  : AppTheme.border),
                        ),
                      ),
                      child: Text(
                        "STEPS: ${steps.length} / 128 [MAX 128]",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: steps.length >= 120
                              ? AppTheme.accentRose
                              : (steps.length >= 96
                                  ? AppTheme.accentAmber
                                  : AppTheme.textPrimary),
                        ),
                      ),
                    ),

                    const Spacer(),

                    // < IMPORT .SONG > Button
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                        foregroundColor: AppTheme.primaryCyan,
                        side: const BorderSide(color: AppTheme.primaryCyan),
                      ),
                      icon: const Icon(Icons.file_open_outlined, size: 16),
                      label: const Text("< IMPORT .SONG >", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => FileImportDialog(
                            title: "IMPORT SONG ARRANGER FILE (.SONG)",
                            extension: AppConstants.extSong,
                            defaultDirectory: AppConstants.songDirectory,
                            onFileLoaded: (bytes, fileName) {
                              cubit.importSongBytes(bytes);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Imported $fileName successfully!"),
                                  backgroundColor: AppTheme.accentEmerald,
                                ),
                              );
                            },
                          ),
                        );
                      },
                    ),

                    const SizedBox(width: 8),

                    // < EXPORT .SONG > Button
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        backgroundColor: AppTheme.surfaceLight,
                        foregroundColor: AppTheme.accentEmerald,
                        side: const BorderSide(color: AppTheme.accentEmerald),
                      ),
                      icon: const Icon(Icons.file_download_outlined, size: 16),
                      label: const Text("< EXPORT .SONG >", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        final bytes = cubit.exportSongBytes();
                        final fileName = "Song${state.currentSong.id.toString().padLeft(3, '0')}${AppConstants.extSong}";
                        final backupCubit = context.read<BackupCubit>();

                        showDialog(
                          context: context,
                          builder: (ctx) => FileExportDialog(
                            title: "EXPORT SONG FILE (.SONG)",
                            defaultFileName: fileName,
                            defaultDirectory: AppConstants.songDirectory,
                            fileBytes: bytes,
                            onSendToHardware: () {
                              backupCubit.transmitSong(state.currentSong.id, bytes);
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Steps Table with Hardware Display Columns
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Column(
                    children: [
                      // Table Header
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: const BoxDecoration(
                          color: AppTheme.surfaceLight,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(11),
                            topRight: Radius.circular(11),
                          ),
                          border: Border(bottom: BorderSide(color: AppTheme.border)),
                        ),
                        child: const Row(
                          children: [
                            SizedBox(
                              width: 50,
                              child: Text(
                                "STEP",
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppTheme.textSecondary),
                              ),
                            ),
                            SizedBox(width: 14),
                            SizedBox(
                              width: 110,
                              child: Text(
                                "PTN NO (001-100)",
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppTheme.textSecondary),
                              ),
                            ),
                            SizedBox(width: 14),
                            Expanded(
                              flex: 3,
                              child: Text(
                                "SEGMENT TYPE (MAIN / FILL)",
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppTheme.textSecondary),
                              ),
                            ),
                            SizedBox(width: 14),
                            SizedBox(
                              width: 110,
                              child: Text(
                                "LOOP (1-99)",
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppTheme.textSecondary),
                              ),
                            ),
                            SizedBox(width: 14),
                            SizedBox(
                              width: 130,
                              child: Text(
                                "FILL INSERT (TICKS)",
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppTheme.textSecondary),
                              ),
                            ),
                            SizedBox(width: 100),
                          ],
                        ),
                      ),

                      // Steps List
                      Expanded(
                        child: steps.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.music_off_outlined, size: 40, color: AppTheme.textMuted),
                                    const SizedBox(height: 8),
                                    const Text(
                                      "No arrangement steps. Click '+ ADD STEP' or '< IMPORT .SONG >' to start arranging.",
                                      style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                                    ),
                                    const SizedBox(height: 12),
                                    ElevatedButton.icon(
                                      icon: const Icon(Icons.add, size: 16),
                                      label: const Text("ADD FIRST STEP"),
                                      onPressed: () => cubit.addStep(),
                                    ),
                                  ],
                                ),
                              )
                            : ListView.separated(
                                itemCount: steps.length,
                                separatorBuilder: (ctx, i) => const Divider(color: AppTheme.border, height: 1),
                                itemBuilder: (context, idx) {
                                  final step = steps[idx];
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                    child: Row(
                                      children: [
                                        // Step Index Badge
                                        Container(
                                          width: 50,
                                          alignment: Alignment.centerLeft,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: AppTheme.primaryCyan.withValues(alpha: 0.15),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              "#${(idx + 1).toString().padLeft(3, '0')}",
                                              style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                color: AppTheme.primaryCyan,
                                                fontFamily: 'monospace',
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),

                                        // Pattern No (1-100)
                                        SizedBox(
                                          width: 110,
                                          child: Row(
                                            children: [
                                              const Text("PTN:", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
                                              const SizedBox(width: 6),
                                              SizedBox(
                                                width: 60,
                                                child: TextFormField(
                                                  initialValue: step.patternNo.toString(),
                                                  key: ValueKey("step_ptn_${idx}_${step.patternNo}"),
                                                  keyboardType: TextInputType.number,
                                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.all(6)),
                                                  onFieldSubmitted: (v) {
                                                    final n = int.tryParse(v);
                                                    if (n != null) cubit.updateStep(idx, step.copyWith(patternNo: n.clamp(1, 100)));
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        const SizedBox(width: 14),

                                        // Segment Type Dropdown
                                        Expanded(
                                          flex: 3,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8),
                                            decoration: BoxDecoration(
                                              color: AppTheme.surfaceLight,
                                              borderRadius: BorderRadius.circular(6),
                                              border: Border.all(color: AppTheme.border),
                                            ),
                                            child: DropdownButton<SongStepType>(
                                              value: step.stepType,
                                              isExpanded: true,
                                              dropdownColor: AppTheme.surfaceLight,
                                              underline: const SizedBox(),
                                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                                              items: SongStepType.values.map((t) {
                                                return DropdownMenuItem(value: t, child: Text(t.label));
                                              }).toList(),
                                              onChanged: (val) {
                                                if (val != null) cubit.updateStep(idx, step.copyWith(stepType: val));
                                              },
                                            ),
                                          ),
                                        ),

                                        const SizedBox(width: 14),

                                        // Loop / Repeat Count (1-99)
                                        SizedBox(
                                          width: 110,
                                          child: Row(
                                            children: [
                                              const Text("LOOP:", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
                                              const SizedBox(width: 6),
                                              SizedBox(
                                                width: 50,
                                                child: TextFormField(
                                                  initialValue: step.repeatCount.toString(),
                                                  key: ValueKey("step_rep_${idx}_${step.repeatCount}"),
                                                  keyboardType: TextInputType.number,
                                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.all(6)),
                                                  onFieldSubmitted: (v) {
                                                    final n = int.tryParse(v);
                                                    if (n != null) cubit.updateStep(idx, step.copyWith(repeatCount: n.clamp(1, 99)));
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        const SizedBox(width: 14),

                                        // Fill Insert Point (Ticks 0-192)
                                        SizedBox(
                                          width: 130,
                                          child: Row(
                                            children: [
                                              const Text("TICKS:", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.bold)),
                                              const SizedBox(width: 6),
                                              SizedBox(
                                                width: 60,
                                                child: TextFormField(
                                                  initialValue: step.fillInsertTicks.toString(),
                                                  key: ValueKey("step_ticks_${idx}_${step.fillInsertTicks}"),
                                                  keyboardType: TextInputType.number,
                                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                                  decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.all(6)),
                                                  onFieldSubmitted: (v) {
                                                    final n = int.tryParse(v);
                                                    if (n != null) cubit.updateStep(idx, step.copyWith(fillInsertTicks: n.clamp(0, 192)));
                                                  },
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),

                                        const Spacer(),

                                        // Step Ordering & Deletion Actions
                                        IconButton(
                                          icon: const Icon(Icons.arrow_upward, size: 16),
                                          tooltip: "Move Step Up",
                                          onPressed: idx > 0 ? () => cubit.moveStep(idx, -1) : null,
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.arrow_downward, size: 16),
                                          tooltip: "Move Step Down",
                                          onPressed: idx < steps.length - 1 ? () => cubit.moveStep(idx, 1) : null,
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, size: 16, color: AppTheme.accentRose),
                                          tooltip: "Delete Step",
                                          onPressed: () => cubit.deleteStep(idx),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
