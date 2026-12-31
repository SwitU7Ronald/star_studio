import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/hardware_constants.dart';
import '../../../core/services/audio_engine.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/pad_definition.dart';
import '../../../shared/widgets/file_export_dialog.dart';
import '../../../shared/widgets/file_import_dialog.dart';
import '../../../shared/widgets/knob_slider.dart';
import '../../backup_sysex/cubit/backup_cubit.dart';
import '../cubit/mapping_cubit.dart';
import '../cubit/mapping_state.dart';

class MapEditorScreen extends StatefulWidget {
  const MapEditorScreen({super.key});

  @override
  State<MapEditorScreen> createState() => _MapEditorScreenState();
}

class _MapEditorScreenState extends State<MapEditorScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Trigger Calibration state per zone (Hardware Level-1 Menu 3)
  final Map<int, int> _sensitivities = {};
  final Map<int, int> _thresholds = {};
  final Map<int, int> _triggerCurves = {};
  int _pedal11Mode = 0; // 0: Trigger (Kick/Pad), 1: Play/Stop Control, 2: Fill Control
  int _pedal12Mode = 0; // 0: Hi-Hat Pedal, 1: Play/Stop Control, 2: Fill Control
  int _splashSensitivity = 5; // 1..8

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    for (int i = 0; i < 15; i++) {
      _sensitivities[i] = 10;
      _thresholds[i] = 4;
      _triggerCurves[i] = 0;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MappingCubit, MappingState>(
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
        final cubit = context.read<MappingCubit>();
        final mappings = state.currentMap.mappings;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Action Strip with Tabs (MIDI MAP vs TRIGGER CALIBRATION)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppTheme.border),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.piano, color: AppTheme.primaryCyan, size: 18),
                    const SizedBox(width: 8),
                    const Text(
                      "SETUP: TRIGGERS & MIDI MAPPING",
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, color: AppTheme.primaryCyan),
                    ),
                    const SizedBox(width: 14),

                    // Sub-tab switcher
                    Container(
                      height: 32,
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceLight,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: AppTheme.borderSubtle),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        isScrollable: true,
                        indicatorColor: AppTheme.primaryCyan,
                        labelColor: AppTheme.primaryCyan,
                        unselectedLabelColor: AppTheme.textSecondary,
                        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                        tabs: const [
                          Tab(text: "1. PAD MIDI NOTE MAP"),
                          Tab(text: "2. HARDWARE TRIGGER CALIBRATION"),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // Preset buttons
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                      onPressed: () => cubit.loadPreset('gm'),
                      child: const Text("RESET GM MAP", style: TextStyle(fontSize: 10)),
                    ),
                    const SizedBox(width: 6),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                      onPressed: () => cubit.loadPreset('pad20adv'),
                      child: const Text("RESET PAD20 DEFAULT", style: TextStyle(fontSize: 10)),
                    ),

                    const SizedBox(width: 10),

                    // IMPORT .MAP
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                      icon: const Icon(Icons.file_open_outlined, size: 14),
                      label: const Text("Import .MAP", style: TextStyle(fontSize: 11)),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (ctx) => FileImportDialog(
                            title: "IMPORT NOTE MAP CONFIG (.MAP)",
                            extension: AppConstants.extMap,
                            defaultDirectory: AppConstants.mapDirectory,
                            onFileLoaded: (bytes, fileName) {
                              cubit.importMapBytes(bytes);
                            },
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 6),

                    // EXPORT .MAP
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        backgroundColor: AppTheme.surfaceLight,
                        foregroundColor: AppTheme.accentEmerald,
                        side: const BorderSide(color: AppTheme.accentEmerald),
                      ),
                      icon: const Icon(Icons.file_download_outlined, size: 14),
                      label: const Text("Export .MAP", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      onPressed: () {
                        final bytes = cubit.exportMapBytes();
                        final fileName = state.currentMap.fileName.isNotEmpty ? state.currentMap.fileName : "Config001${AppConstants.extMap}";
                        final backupCubit = context.read<BackupCubit>();

                        showDialog(
                          context: context,
                          builder: (ctx) => FileExportDialog(
                            title: "EXPORT NOTE MAP (.MAP)",
                            defaultFileName: fileName,
                            defaultDirectory: AppConstants.mapDirectory,
                            fileBytes: bytes,
                            onSendToHardware: () {
                              backupCubit.transmitMap(1, bytes);
                            },
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // Tab Views: Tab 1 (MIDI Map Table) vs Tab 2 (Trigger Settings Table)
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    // TAB 1: MIDI NOTE ASSIGNMENTS (15 ZONES)
                    _buildNoteMapTable(context, cubit, mappings),

                    // TAB 2: TRIGGER CALIBRATION (Menu 3: Sensitivity, Threshold, Curves, Pedals)
                    _buildTriggerCalibrationTab(context),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildNoteMapTable(BuildContext context, MappingCubit cubit, List<dynamic> mappings) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        children: [
          // Table Column Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: const BoxDecoration(
              color: AppTheme.surfaceLight,
              borderRadius: BorderRadius.only(topLeft: Radius.circular(9), topRight: Radius.circular(9)),
              border: Border(bottom: BorderSide(color: AppTheme.border)),
            ),
            child: const Row(
              children: [
                SizedBox(width: 30, child: Text("#", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.textSecondary))),
                SizedBox(width: 10),
                Expanded(flex: 2, child: Text("HARDWARE PAD ZONE", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.textSecondary))),
                Expanded(flex: 3, child: Text("DESCRIPTION & POSITION", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.textSecondary))),
                SizedBox(width: 80, child: Text("NOTE NAME", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.textSecondary))),
                SizedBox(width: 12),
                SizedBox(width: 80, child: Text("MIDI NOTE (0-127)", style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: AppTheme.textSecondary))),
                SizedBox(width: 40),
              ],
            ),
          ),

          // Mapping Rows
          Expanded(
            child: ListView.separated(
              itemCount: mappings.length,
              separatorBuilder: (ctx, i) => const Divider(color: AppTheme.borderSubtle, height: 1),
              itemBuilder: (context, idx) {
                final m = mappings[idx];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 30,
                        child: Text(
                          "${idx + 1}",
                          style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryCyan, fontSize: 12),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 2,
                        child: Text(m.padName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(m.description, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11.5)),
                      ),
                      Container(
                        width: 70,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(4)),
                        child: Text(
                          m.noteName,
                          style: const TextStyle(fontWeight: FontWeight.w900, color: AppTheme.accentAmber, fontFamily: 'monospace', fontSize: 11),
                        ),
                      ),
                      const SizedBox(width: 12),
                      SizedBox(
                        width: 80,
                        child: TextFormField(
                          initialValue: m.midiNote.toString(),
                          key: ValueKey("${m.padIndex}_${m.midiNote}"),
                          keyboardType: TextInputType.number,
                          style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
                          decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6)),
                          onFieldSubmitted: (val) {
                            final n = int.tryParse(val);
                            if (n != null) cubit.updatePadNote(m.padIndex, n);
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(Icons.volume_up_rounded, size: 16, color: AppTheme.primaryCyan),
                        tooltip: "Audition Note",
                        onPressed: () {
                          AudioEngine().playPadSound(m.padIndex, velocity: 110);
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTriggerCalibrationTab(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.primaryCyan.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.primaryCyan.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.tune, color: AppTheme.primaryCyan, size: 18),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "HARDWARE TRIGGER CALIBRATION (Level-1 Menu 3: Sensitivity 1-16, Threshold 1-16, Dynamic Curves, Foot Pedals 11 & 12)",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryCyan),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // Foot Pedal Controls Header
          Row(
            children: [
              // Pedal 11 (General / Kick Pedal)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppTheme.borderSubtle)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("PEDAL 11 FUNCTION", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      DropdownButton<int>(
                        value: _pedal11Mode,
                        isExpanded: true,
                        isDense: true,
                        dropdownColor: AppTheme.surfaceLight,
                        underline: const SizedBox(),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.accentEmerald),
                        items: const [
                          DropdownMenuItem(value: 0, child: Text("Trigger (Kick / Pad)")),
                          DropdownMenuItem(value: 1, child: Text("Play / Stop Control")),
                          DropdownMenuItem(value: 2, child: Text("Fill Control")),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _pedal11Mode = val);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Pedal 12 (Hi-Hat Control Pedal)
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(8), border: Border.all(color: AppTheme.borderSubtle)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("PEDAL 12 FUNCTION", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                      const SizedBox(height: 4),
                      DropdownButton<int>(
                        value: _pedal12Mode,
                        isExpanded: true,
                        isDense: true,
                        dropdownColor: AppTheme.surfaceLight,
                        underline: const SizedBox(),
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryCyan),
                        items: const [
                          DropdownMenuItem(value: 0, child: Text("Hi-Hat Pedal (Continuous)")),
                          DropdownMenuItem(value: 1, child: Text("Play / Stop Control")),
                          DropdownMenuItem(value: 2, child: Text("Fill Control")),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _pedal12Mode = val);
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Splash Sensitivity (Pedal 12)
              Expanded(
                child: ParameterSlider(
                  label: "SPLASH SENS (1-8)",
                  value: _splashSensitivity,
                  min: 1,
                  max: 8,
                  activeColor: AppTheme.accentAmber,
                  onChanged: (val) => setState(() => _splashSensitivity = val),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // 15 Trigger Zones Table
          Expanded(
            child: ListView.separated(
              itemCount: 15,
              separatorBuilder: (ctx, i) => const Divider(color: AppTheme.borderSubtle, height: 1),
              itemBuilder: (context, idx) {
                final def = PadDefinition.byIndex(idx);
                final sens = _sensitivities[idx] ?? 10;
                final thresh = _thresholds[idx] ?? 4;
                final curve = _triggerCurves[idx] ?? 0;

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 110,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(def.shortLabel, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: AppTheme.primaryCyan)),
                            Text(def.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 9.5, color: AppTheme.textSecondary)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),

                      // Sensitivity (1..16)
                      Expanded(
                        flex: 2,
                        child: ParameterSlider(
                          label: "SENS (1-16)",
                          value: sens,
                          min: 1,
                          max: 16,
                          activeColor: AppTheme.accentEmerald,
                          onChanged: (val) => setState(() => _sensitivities[idx] = val),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Threshold (1..16)
                      Expanded(
                        flex: 2,
                        child: ParameterSlider(
                          label: "THRESH (1-16)",
                          value: thresh,
                          min: 1,
                          max: 16,
                          activeColor: AppTheme.accentAmber,
                          onChanged: (val) => setState(() => _thresholds[idx] = val),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Velocity Curve
                      Expanded(
                        flex: 3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: AppTheme.surfaceLight, borderRadius: BorderRadius.circular(6), border: Border.all(color: AppTheme.borderSubtle)),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("CURVE", style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.textSecondary)),
                              DropdownButton<int>(
                                value: curve,
                                isExpanded: true,
                                isDense: true,
                                dropdownColor: AppTheme.surfaceLight,
                                underline: const SizedBox(),
                                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                                items: List.generate(HardwareConstants.triggerCurveNames.length, (i) {
                                  return DropdownMenuItem(value: i, child: Text(HardwareConstants.triggerCurveNames[i], overflow: TextOverflow.ellipsis));
                                }),
                                onChanged: (val) {
                                  if (val != null) setState(() => _triggerCurves[idx] = val);
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
