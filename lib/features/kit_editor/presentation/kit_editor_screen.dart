import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/hardware_constants.dart';
import '../../../core/protocol/file_codec.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/pad_definition.dart';
import '../../../shared/widgets/file_export_dialog.dart';
import '../../../shared/widgets/file_import_dialog.dart';
import '../../../shared/widgets/knob_slider.dart';
import '../../../shared/widgets/voice_search_dialog.dart';
import '../../backup_sysex/cubit/backup_cubit.dart';
import '../cubit/kit_cubit.dart';
import '../cubit/kit_state.dart';
import '../models/kit_model.dart';

class KitEditorScreen extends StatelessWidget {
  const KitEditorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<KitCubit, KitState>(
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
        final cubit = context.read<KitCubit>();
        final backupCubit = context.read<BackupCubit>();
        final padDef = PadDefinition.byIndex(state.selectedPadIndex);
        final layer = state.selectedLayerConfig;
        final kit = state.currentKit;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. KIT MASTER BAR: [SLOT], [NAME], [VOLUME], [MASTER FX], [IMPORT/EXPORT]
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.album_outlined, color: AppTheme.primaryCyan, size: 18),
                        const SizedBox(width: 8),

                        // Kit Slot Selector (User 51-100 or Preset 1-50)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text("KIT SLOT", style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                            DropdownButton<int>(
                              value: kit.id,
                              dropdownColor: AppTheme.surfaceLight,
                              underline: const SizedBox(),
                              isDense: true,
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppTheme.primaryCyan, fontFamily: 'monospace'),
                              items: List.generate(50, (i) {
                                final slot = 51 + i;
                                return DropdownMenuItem(
                                  value: slot,
                                  child: Text("U${slot.toString().padLeft(3, '0')} (User)"),
                                );
                              }),
                              onChanged: (val) {
                                if (val != null) {
                                  cubit.loadKit(kit.copyWith(id: val));
                                }
                              },
                            ),
                          ],
                        ),

                        const SizedBox(width: 14),

                        // Kit Name
                        Expanded(
                          flex: 3,
                          child: TextFormField(
                            initialValue: kit.name,
                            key: ValueKey(kit.id),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5, color: AppTheme.textPrimary),
                            decoration: const InputDecoration(
                              labelText: "KIT NAME (1-12 Chars)",
                              isDense: true,
                              prefixIcon: Icon(Icons.edit, size: 14, color: AppTheme.primaryCyan),
                            ),
                            onChanged: (val) => cubit.updateKitName(val),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // Kit Master Volume
                        Expanded(
                          flex: 3,
                          child: ParameterSlider(
                            label: "MASTER VOL (0-32)",
                            value: kit.masterVolume,
                            min: 0,
                            max: 32,
                            activeColor: AppTheme.accentEmerald,
                            onChanged: (val) => cubit.updateMasterVolume(val),
                          ),
                        ),

                        const SizedBox(width: 10),

                        // Import / Export Buttons
                        OutlinedButton.icon(
                          icon: const Icon(Icons.file_open_outlined, size: 14),
                          label: const Text("Import .KIT", style: TextStyle(fontSize: 11)),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => FileImportDialog(
                                title: "IMPORT DRUM KIT (.KIT)",
                                extension: AppConstants.extKit,
                                defaultDirectory: AppConstants.kitDirectory,
                                onFileLoaded: (bytes, fileName) {
                                  cubit.importKitBytes(bytes);
                                },
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 6),
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryCyan, foregroundColor: Colors.black),
                          icon: const Icon(Icons.file_download_outlined, size: 14),
                          label: const Text("Export .KIT", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                          onPressed: () {
                            final bytes = FileCodec.encodeKit(kit);
                            final fileName = "Kit${kit.id.toString().padLeft(3, '0')}${AppConstants.extKit}";

                            showDialog(
                              context: context,
                              builder: (ctx) => FileExportDialog(
                                title: "EXPORT DRUM KIT",
                                defaultFileName: fileName,
                                defaultDirectory: AppConstants.kitDirectory,
                                fileBytes: bytes,
                                onSendToHardware: () {
                                  backupCubit.transmitUserKit(kit.id, bytes);
                                },
                              ),
                            );
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),
                    const Divider(height: 1, color: AppTheme.borderSubtle),
                    const SizedBox(height: 8),

                    // Master DSP Reverb & Kit Link Bar
                    Row(
                      children: [
                        // FX ON / OFF Toggle
                        FilterChip(
                          selected: kit.fxOn,
                          label: Text(kit.fxOn ? "MASTER FX: ON" : "MASTER FX: OFF", style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: kit.fxOn ? Colors.black : AppTheme.textSecondary)),
                          selectedColor: AppTheme.primaryCyan,
                          backgroundColor: AppTheme.surfaceLight,
                          onSelected: (val) => cubit.toggleFx(val),
                        ),
                        const SizedBox(width: 10),

                        // FX Algorithm Type (8 types)
                        const Text("TYPE: ", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                        DropdownButton<int>(
                          value: kit.fxType,
                          dropdownColor: AppTheme.surfaceLight,
                          underline: const SizedBox(),
                          isDense: true,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11.5, color: AppTheme.textPrimary),
                          items: List.generate(KitModel.fxTypeNames.length, (i) {
                            return DropdownMenuItem(value: i, child: Text(KitModel.fxTypeNames[i]));
                          }),
                          onChanged: (val) {
                            if (val != null) cubit.updateFxType(val);
                          },
                        ),

                        const SizedBox(width: 16),

                        // FX Time
                        Expanded(
                          child: ParameterSlider(
                            label: "FX TIME (0-32)",
                            value: kit.fxTime,
                            min: 0,
                            max: 32,
                            activeColor: AppTheme.primaryCyan,
                            onChanged: (val) => cubit.updateFxTime(val),
                          ),
                        ),

                        const SizedBox(width: 12),

                        // FX Return Level
                        Expanded(
                          child: ParameterSlider(
                            label: "FX RETURN (0-32)",
                            value: kit.fxLevel,
                            min: 0,
                            max: 32,
                            activeColor: AppTheme.primaryCyan,
                            onChanged: (val) => cubit.updateFxLevel(val),
                          ),
                        ),

                        const SizedBox(width: 16),

                        // Kit Link Mode (Ptn Auto vs Manual)
                        SegmentedButton<int>(
                          segments: const [
                            ButtonSegment(value: 0, label: Text("Link: Ptn", style: TextStyle(fontSize: 10.5))),
                            ButtonSegment(value: 1, label: Text("Manual", style: TextStyle(fontSize: 10.5))),
                          ],
                          selected: {kit.kitLinkMode},
                          onSelectionChanged: (val) => cubit.updateKitLinkMode(val.first),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // 2. SELECTED PAD EDITING CARD (3 LAYERS & PARAMETERS)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: Pad Name, Layer Tabs (L1, L2, L3, ALL), Voice Finder
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "EDITING: ${padDef.name.toUpperCase()} (${padDef.description})",
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppTheme.primaryCyan),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "VOICE: ${layer.voiceName} [ID: ${layer.voiceId.toString().padLeft(4, '0')}]",
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: AppTheme.accentAmber),
                            ),
                          ],
                        ),

                        // 3-Layer + ALL Mode Segmented Selector
                        Row(
                          children: [
                            SegmentedButton<int>(
                              segments: const [
                                ButtonSegment(value: 0, label: Text("Layer 1", style: TextStyle(fontSize: 11))),
                                ButtonSegment(value: 1, label: Text("Layer 2", style: TextStyle(fontSize: 11))),
                                ButtonSegment(value: 2, label: Text("Layer 3", style: TextStyle(fontSize: 11))),
                                ButtonSegment(value: 3, label: Text("ALL / Bank", style: TextStyle(fontSize: 11))),
                              ],
                              selected: {state.activeLayerIndex},
                              onSelectionChanged: (val) => cubit.selectLayer(val.first),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.copy_rounded, size: 13),
                              label: const Text("Copy", style: TextStyle(fontSize: 11)),
                              onPressed: () => cubit.copyPad(),
                            ),
                            const SizedBox(width: 4),
                            OutlinedButton.icon(
                              icon: const Icon(Icons.paste_rounded, size: 13),
                              label: const Text("Paste", style: TextStyle(fontSize: 11)),
                              onPressed: state.copiedPad != null ? () => cubit.pastePad() : null,
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.search, size: 14),
                              label: const Text("Browse Voices", style: TextStyle(fontSize: 11.5)),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => VoiceSearchDialog(
                                    currentVoiceId: layer.voiceId,
                                    onSelect: (v) => cubit.updateVoice(v.id, v.name),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // Primary Pad Parameter Sliders: VOL, PAN, PIT, REV
                    Row(
                      children: [
                        Expanded(
                          child: ParameterSlider(
                            label: "VOL (0-32)",
                            value: layer.volume,
                            min: 0,
                            max: 32,
                            activeColor: AppTheme.accentEmerald,
                            onChanged: (val) => cubit.updateVolume(val),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ParameterSlider(
                            label: "PAN (L8..CTR..R8)",
                            value: layer.pan,
                            min: -8,
                            max: 8,
                            displayValue: layer.pan == 0 ? "CTR" : (layer.pan < 0 ? "L${layer.pan.abs()}" : "R${layer.pan}"),
                            activeColor: AppTheme.accentAmber,
                            onChanged: (val) => cubit.updatePan(val),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ParameterSlider(
                            label: "PIT (-12..+12)",
                            value: layer.pitch,
                            min: -12,
                            max: 12,
                            unit: "semi",
                            activeColor: AppTheme.accentRose,
                            onChanged: (val) => cubit.updatePitch(val),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ParameterSlider(
                            label: "FX SEND (0-32)",
                            value: layer.reverb,
                            min: 0,
                            max: 32,
                            activeColor: AppTheme.primaryCyan,
                            onChanged: (val) => cubit.updateReverb(val),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Secondary Pad Parameters: DECAY (-5..0), 30 CURVES, CHOKE, POLY/MONO, REPEAT
                    Row(
                      children: [
                        // Decay: Hardware Manual specifies -5..0
                        Expanded(
                          child: ParameterSlider(
                            label: "DECAY (-5..0)",
                            value: layer.decay,
                            min: -5,
                            max: 0,
                            activeColor: AppTheme.accentAmber,
                            onChanged: (val) => cubit.updateDecay(val),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Velocity Curve (30 Curves)
                        Expanded(
                          flex: 2,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.borderSubtle),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text("VELOCITY CURVE / MULTI-LAYER WINDOW", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                                DropdownButton<int>(
                                  value: layer.curve.clamp(0, 29),
                                  isExpanded: true,
                                  isDense: true,
                                  dropdownColor: AppTheme.surfaceLight,
                                  underline: const SizedBox(),
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryCyan),
                                  items: List.generate(KitModel.velocityCurveNames.length, (i) {
                                    return DropdownMenuItem(
                                      value: i,
                                      child: Text(
                                        "${i + 1}: ${KitModel.velocityCurveNames[i]}",
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }),
                                  onChanged: (val) {
                                    if (val != null) cubit.updateCurve(val);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Exclusive Choke Group (0: Off, 1: Hi-Hat, 2: Percussion)
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppTheme.surfaceLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.borderSubtle),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text("CHOKE GROUP", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                                DropdownButton<int>(
                                  value: layer.exclusiveGroup,
                                  isExpanded: true,
                                  isDense: true,
                                  dropdownColor: AppTheme.surfaceLight,
                                  underline: const SizedBox(),
                                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                                  items: List.generate(HardwareConstants.exclusiveGroupNames.length, (i) {
                                    return DropdownMenuItem(value: i, child: Text(HardwareConstants.exclusiveGroupNames[i]));
                                  }),
                                  onChanged: (val) {
                                    if (val != null) cubit.updateExclusiveGroup(val);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // Voice Mode (Poly/Mono) & Repeat & Retrigger
                    Row(
                      children: [
                        // Voice Mode: Polyphony vs Monophony
                        SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: false, label: Text("Polyphony", style: TextStyle(fontSize: 10.5))),
                            ButtonSegment(value: true, label: Text("Monophony", style: TextStyle(fontSize: 10.5))),
                          ],
                          selected: {layer.isMono},
                          onSelectionChanged: (val) => cubit.updateVoiceMode(val.first),
                        ),

                        const SizedBox(width: 12),

                        // Repeat Rate: OFF, 1/2, 1/3, 1/4, 1/6, 1/8
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.borderSubtle),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text("REPEAT: ", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                              DropdownButton<int>(
                                value: layer.repeatRate,
                                dropdownColor: AppTheme.surfaceLight,
                                underline: const SizedBox(),
                                isDense: true,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryCyan),
                                items: List.generate(HardwareConstants.repeatSubdivisions.length, (i) {
                                  return DropdownMenuItem(value: i, child: Text(HardwareConstants.repeatSubdivisions[i]));
                                }),
                                onChanged: (val) {
                                  if (val != null) {
                                    cubit.updateRepeatRate(val);
                                    cubit.updateRepeat(val > 0);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 10),

                        // Repeat Times: OFF, 2, 3, 4, 5, 6, 7, 8
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppTheme.borderSubtle),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text("TIMES: ", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                              DropdownButton<int>(
                                value: layer.repeatTimes,
                                dropdownColor: AppTheme.surfaceLight,
                                underline: const SizedBox(),
                                isDense: true,
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryCyan),
                                items: [
                                  const DropdownMenuItem(value: 0, child: Text("OFF")),
                                  ...List.generate(7, (i) {
                                    final count = i + 2;
                                    return DropdownMenuItem(value: count, child: Text("$count Hits"));
                                  }),
                                ],
                                onChanged: (val) {
                                  if (val != null) cubit.updateRepeatTimes(val);
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
