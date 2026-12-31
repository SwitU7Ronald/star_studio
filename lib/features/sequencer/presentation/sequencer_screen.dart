import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/hardware_constants.dart';
import '../../../core/protocol/file_codec.dart';
import '../../../core/services/audio_engine.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/pad_definition.dart';
import '../../../shared/widgets/file_export_dialog.dart';
import '../../../shared/widgets/file_import_dialog.dart';
import '../../../shared/widgets/knob_slider.dart';
import '../../backup_sysex/cubit/backup_cubit.dart';
import '../cubit/sequencer_cubit.dart';
import '../cubit/sequencer_state.dart';
import '../models/pattern_model.dart';
import 'widgets/step_properties_dialog.dart';

class SequencerScreen extends StatefulWidget {
  const SequencerScreen({super.key});

  @override
  State<SequencerScreen> createState() => _SequencerScreenState();
}

class _SequencerScreenState extends State<SequencerScreen> {
  Timer? _playbackTimer;

  // Level-1 Menu 7 (Record Setup) state
  int _lengthBars = 4; // 1..128
  int _resolutionIndex = 0; // Off (1/768), 1/4, 1/6, 1/8, 1/12, 1/16, 1/24, 1/32, 1/48, 1/64
  int _swingPercent = 50; // 50..75%

  @override
  void dispose() {
    _playbackTimer?.cancel();
    super.dispose();
  }

  void _togglePlayback(SequencerCubit cubit, SequencerState state) {
    if (state.isPlaying) {
      _playbackTimer?.cancel();
      cubit.setPlaying(false);
    } else {
      cubit.setPlaying(true);
      cubit.setPlaybackStep(0);
      final intervalMs = ((60000 / state.currentPattern.tempo) / 4).round();

      _playbackTimer = Timer.periodic(Duration(milliseconds: intervalMs), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        final nextStep = (cubit.state.currentStep + 1) % 16;
        cubit.setPlaybackStep(nextStep);

        // Audition hit notes at this step
        final seg = cubit.state.activeSegment;
        for (final note in seg.notes) {
          if (note.step == nextStep) {
            AudioEngine().playPadSound(note.padIndex, velocity: note.velocity);
          }
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SequencerCubit, SequencerState>(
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
        final cubit = context.read<SequencerCubit>();
        final seg = state.activeSegment;
        final ptn = state.currentPattern;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. TOP CONTROL BAR: Slot, Name, Transport, Sub-sets (A, A-Fill, B, B-Fill), Import/Export
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Play / Stop Transport Button
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: state.isPlaying ? AppTheme.accentRose : AppTheme.primaryCyan,
                            foregroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          ),
                          icon: Icon(state.isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 18),
                          label: Text(state.isPlaying ? "STOP" : "PLAY GROOVE", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5)),
                          onPressed: () => _togglePlayback(cubit, state),
                        ),

                        const SizedBox(width: 12),

                        // Pattern Slot
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("PATTERN SET", style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                            DropdownButton<int>(
                              value: ptn.id,
                              dropdownColor: AppTheme.surfaceLight,
                              underline: const SizedBox(),
                              isDense: true,
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12.5, color: AppTheme.primaryCyan, fontFamily: 'monospace'),
                              items: List.generate(50, (i) {
                                final slot = 51 + i;
                                return DropdownMenuItem(value: slot, child: Text("P${slot.toString().padLeft(3, '0')} (User)"));
                              }),
                              onChanged: (val) {
                                if (val != null) cubit.loadPattern(ptn.copyWith(id: val));
                              },
                            ),
                          ],
                        ),

                        const SizedBox(width: 12),

                        // Pattern Name
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            initialValue: ptn.name,
                            key: ValueKey(ptn.id),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textPrimary),
                            decoration: const InputDecoration(labelText: "PATTERN NAME", isDense: true),
                            onChanged: (val) => cubit.updatePatternName(val),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Master Tempo (20-255 BPM)
                        Expanded(
                          flex: 2,
                          child: ParameterSlider(
                            label: "TEMPO (20-255 BPM)",
                            value: ptn.tempo,
                            min: 20,
                            max: 255,
                            unit: "BPM",
                            activeColor: AppTheme.accentAmber,
                            onChanged: (v) => cubit.updateTempo(v),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Hardware Event Limit: < 300 notes
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: ptn.totalNotesCount >= 280
                                ? AppTheme.accentRose.withValues(alpha: 0.2)
                                : AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: ptn.totalNotesCount >= 280 ? AppTheme.accentRose : AppTheme.borderSubtle,
                            ),
                          ),
                          child: Text(
                            "Notes: ${ptn.totalNotesCount} / 300",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: ptn.totalNotesCount >= 280 ? AppTheme.accentRose : AppTheme.textPrimary,
                              fontFamily: 'monospace',
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        // Import / Export
                        OutlinedButton.icon(
                          icon: const Icon(Icons.file_open_outlined, size: 14),
                          label: const Text("Import .PTN", style: TextStyle(fontSize: 11)),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => FileImportDialog(
                                title: "IMPORT RHYTHM PATTERN (.PTN)",
                                extension: AppConstants.extPattern,
                                defaultDirectory: AppConstants.patternDirectory,
                                onFileLoaded: (bytes, fileName) {
                                  cubit.importPatternBytes(bytes);
                                },
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryCyan, foregroundColor: Colors.black),
                          icon: const Icon(Icons.file_download_outlined, size: 14),
                          label: const Text("Export .PTN", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          onPressed: () {
                            final bytes = FileCodec.encodePattern(ptn);
                            final fileName = "Ptn${ptn.id.toString().padLeft(3, '0')}${AppConstants.extPattern}";
                            final backupCubit = context.read<BackupCubit>();

                            showDialog(
                              context: context,
                              builder: (ctx) => FileExportDialog(
                                title: "EXPORT RHYTHM PATTERN",
                                defaultFileName: fileName,
                                defaultDirectory: AppConstants.patternDirectory,
                                fileBytes: bytes,
                                onSendToHardware: () {
                                  backupCubit.transmitUserPattern(ptn.id, bytes);
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),
                    const Divider(height: 1, color: AppTheme.borderSubtle),
                    const SizedBox(height: 6),

                    // Sub-set & Fill Selector Bar + Record Setup parameters
                    Row(
                      children: [
                        // Sub-set Tabs: Sub-set A (Main A, Fill A) & Sub-set B (Main B, Fill B)
                        const Text("SUB-SET: ", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                        SegmentedButton<PatternSegmentType>(
                          segments: const [
                            ButtonSegment(value: PatternSegmentType.aMain, label: Text("Main A", style: TextStyle(fontSize: 11))),
                            ButtonSegment(value: PatternSegmentType.aFill, label: Text("Fill A", style: TextStyle(fontSize: 11))),
                            ButtonSegment(value: PatternSegmentType.bMain, label: Text("Main B", style: TextStyle(fontSize: 11))),
                            ButtonSegment(value: PatternSegmentType.bFill, label: Text("Fill B", style: TextStyle(fontSize: 11))),
                          ],
                          selected: {state.activeSegmentType},
                          onSelectionChanged: (val) => cubit.selectSegment(val.first),
                        ),

                        const SizedBox(width: 10),

                        // Copy / Paste / Clear Segment
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                          onPressed: () => cubit.copySegment(),
                          child: const Text("Copy", style: TextStyle(fontSize: 10.5)),
                        ),
                        const SizedBox(width: 4),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                          onPressed: state.copiedSegment != null ? () => cubit.pasteSegment() : null,
                          child: const Text("Paste", style: TextStyle(fontSize: 10.5)),
                        ),
                        const SizedBox(width: 4),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                          onPressed: () => cubit.clearCurrentSegment(),
                          child: const Text("Clear", style: TextStyle(fontSize: 10.5)),
                        ),

                        const Spacer(),

                        // Length (1-128 Bars)
                        SizedBox(
                          width: 120,
                          child: ParameterStepper(
                            label: "LENGTH (BARS)",
                            value: _lengthBars,
                            min: 1,
                            max: 128,
                            onChanged: (v) => setState(() => _lengthBars = v),
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Quantize Resolution Dropdown
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppTheme.borderSubtle)),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text("QUANTIZE: ", style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                              DropdownButton<int>(
                                value: _resolutionIndex,
                                dropdownColor: AppTheme.surfaceLight,
                                underline: const SizedBox(),
                                isDense: true,
                                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppTheme.primaryCyan),
                                items: List.generate(HardwareConstants.quantizeResolutionNames.length, (i) {
                                  return DropdownMenuItem(value: i, child: Text(HardwareConstants.quantizeResolutionNames[i]));
                                }),
                                onChanged: (val) {
                                  if (val != null) setState(() => _resolutionIndex = val);
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Swing (50-75%)
                        SizedBox(
                          width: 130,
                          child: ParameterSlider(
                            label: "SWING (50-75%)",
                            value: _swingPercent,
                            min: 50,
                            max: 75,
                            unit: "%",
                            activeColor: AppTheme.accentEmerald,
                            onChanged: (v) => setState(() => _swingPercent = v),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Click step cell to toggle note | Long-press or right-click cell to edit Velocity & Micro-timing",
                    style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                  ),
                  Text(
                    "Editing: ${state.activeSegmentType.label} • 16-Step Grid (192 PPQN)",
                    style: const TextStyle(fontSize: 11, color: AppTheme.accentAmber, fontWeight: FontWeight.bold),
                  ),
                ],
              ),

              const SizedBox(height: 6),

              // 2. STEP MATRIX: 15 PADS X 16 STEPS (FULL SCREEN WIDTH)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: ListView.builder(
                    itemCount: 15,
                    itemBuilder: (context, padIdx) {
                      final def = PadDefinition.byIndex(padIdx);

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 100,
                              child: Text(
                                def.shortLabel,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.primaryCyan),
                              ),
                            ),
                            ...List.generate(16, (s) {
                              final hasNote = seg.hasNote(padIdx, s);
                              final note = seg.getNote(padIdx, s);
                              final isCurrent = state.isPlaying && state.currentStep == s;

                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 1.5),
                                  child: GestureDetector(
                                    onTap: () {
                                      cubit.toggleNote(padIdx, s);
                                      if (!hasNote) {
                                        AudioEngine().playPadSound(padIdx, velocity: 100);
                                      }
                                    },
                                    onLongPress: () {
                                      showDialog(
                                        context: context,
                                        builder: (ctx) => StepPropertiesDialog(
                                          padIndex: padIdx,
                                          step: s,
                                          initialVelocity: note?.velocity ?? 100,
                                          initialTick: note?.tick ?? 0,
                                          onApply: (vel, tick) => cubit.updateNoteProperties(padIdx, s, vel, tick),
                                          onDelete: () => cubit.toggleNote(padIdx, s),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      height: 26,
                                      decoration: BoxDecoration(
                                        color: isCurrent
                                            ? AppTheme.accentRose.withValues(alpha: 0.5)
                                            : (hasNote ? AppTheme.primaryCyan : AppTheme.padSurfaceSubtle),
                                        borderRadius: BorderRadius.circular(4),
                                        border: Border.all(
                                          color: isCurrent
                                              ? AppTheme.accentRose
                                              : (hasNote ? Colors.white : AppTheme.borderSubtle),
                                          width: isCurrent || hasNote ? 1.5 : 1,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: hasNote && (note?.tick ?? 0) > 0
                                          ? Text(
                                              "+${note!.tick}",
                                              style: const TextStyle(fontSize: 7, fontWeight: FontWeight.w900, color: Colors.black),
                                            )
                                          : null,
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      );
                    },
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
