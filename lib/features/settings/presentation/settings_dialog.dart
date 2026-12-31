import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/hardware_constants.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/knob_slider.dart';
import '../cubit/settings_cubit.dart';
import '../cubit/settings_state.dart';

class SettingsDialog extends StatefulWidget {
  const SettingsDialog({super.key});

  @override
  State<SettingsDialog> createState() => _SettingsDialogState();
}

class _SettingsDialogState extends State<SettingsDialog> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Level-1 Menu 4 (Metronome)
  int _metroClick = 1; // 0: OFF, 1: ON, 2: RECORD, 3: PLYBAK
  int _metroInterval = 0; // 0: 1/4, 1: 1/8, 2: 1/12, 3: 1/16, 4: 1/24
  int _metroVolume = 25; // 0..32 (Default 25)

  // Level-1 Menu 5 (MIDI Setup)
  int _midiChannel = 10; // 1..16 (Default 10)
  int _syncMode = 0; // 0: Master (Output Clock F8), 1: External (Input Clock)
  bool _softThrough = false; // Soft MIDI thru
  bool _patternOutput = false; // Output pattern MIDI
  bool _padOutput = true; // Output pad MIDI
  bool _padInput = true; // Accept pad input MIDI

  // Level-1 Menu 6 (Utility)
  int _autoShutTime = 0; // 0: 30 Mins, 1: 60 Mins, 2: OFF

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, state) {
        final settings = state.settings;
        final cubit = context.read<SettingsCubit>();

        return Dialog(
          backgroundColor: AppTheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppTheme.border),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800, maxHeight: 620),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.tune, color: AppTheme.primaryCyan, size: 20),
                          SizedBox(width: 8),
                          Text(
                            "ROCKSTAR PAD20 HARDWARE SYSTEM CONFIGURATION",
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.6),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppTheme.textSecondary, size: 18),
                        onPressed: () => Navigator.of(context).pop(),
                      )
                    ],
                  ),
                  const SizedBox(height: 10),
                  TabBar(
                    controller: _tabController,
                    indicatorColor: AppTheme.primaryCyan,
                    labelColor: AppTheme.primaryCyan,
                    unselectedLabelColor: AppTheme.textSecondary,
                    labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                    tabs: const [
                      Tab(text: "1. METRONOME (MENU 4)"),
                      Tab(text: "2. MIDI SETUP (MENU 5)"),
                      Tab(text: "3. UTILITY (MENU 6)"),
                      Tab(text: "4. APP PREFERENCES"),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        // TAB 1: METRONOME (Menu 4)
                        ListView(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryCyan.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.primaryCyan.withValues(alpha: 0.3)),
                              ),
                              child: const Text(
                                "HARDWARE LEVEL-1 MENU 4: METRONOME ENGINE (Click Mode, Click Subdivisions, Master Click Volume 0-32)",
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryCyan),
                              ),
                            ),
                            const SizedBox(height: 14),
                            ListTile(
                              title: const Text("CLICK SOUND MODE", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("OFF, ON (Always), RECORD (Only while recording), PLYBAK (Only during playback)", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              trailing: SegmentedButton<int>(
                                segments: const [
                                  ButtonSegment(value: 0, label: Text("OFF", style: TextStyle(fontSize: 10.5))),
                                  ButtonSegment(value: 1, label: Text("ON", style: TextStyle(fontSize: 10.5))),
                                  ButtonSegment(value: 2, label: Text("RECORD", style: TextStyle(fontSize: 10.5))),
                                  ButtonSegment(value: 3, label: Text("PLYBAK", style: TextStyle(fontSize: 10.5))),
                                ],
                                selected: {_metroClick},
                                onSelectionChanged: (val) => setState(() => _metroClick = val.first),
                              ),
                            ),
                            const Divider(color: AppTheme.borderSubtle),
                            ListTile(
                              title: const Text("CLICK INTERVAL SUBDIVISION", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Rhythm subdivision: 1/4 (Default), 1/8, 1/12, 1/16, 1/24", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              trailing: DropdownButton<int>(
                                value: _metroInterval,
                                dropdownColor: AppTheme.surfaceLight,
                                underline: const SizedBox(),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.primaryCyan),
                                items: List.generate(HardwareConstants.metroIntervalNames.length, (i) {
                                  return DropdownMenuItem(value: i, child: Text(HardwareConstants.metroIntervalNames[i]));
                                }),
                                onChanged: (val) {
                                  if (val != null) setState(() => _metroInterval = val);
                                },
                              ),
                            ),
                            const Divider(color: AppTheme.borderSubtle),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              child: ParameterSlider(
                                label: "CLICK VOLUME (0-32, DEFAULT: 25)",
                                value: _metroVolume,
                                min: 0,
                                max: 32,
                                activeColor: AppTheme.accentEmerald,
                                onChanged: (v) => setState(() => _metroVolume = v),
                              ),
                            ),
                          ],
                        ),

                        // TAB 2: MIDI SETUP (Menu 5)
                        ListView(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryCyan.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.primaryCyan.withValues(alpha: 0.3)),
                              ),
                              child: const Text(
                                "HARDWARE LEVEL-1 MENU 5: MIDI SETUP (Channel, Clock Sync Mode, Soft Through, Event Routing)",
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryCyan),
                              ),
                            ),
                            const SizedBox(height: 12),
                            ListTile(
                              title: const Text("BASIC MIDI CHANNEL", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Hardware Drum Kit Transmission Channel (Default: 10)", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              trailing: DropdownButton<int>(
                                value: _midiChannel,
                                dropdownColor: AppTheme.surfaceLight,
                                underline: const SizedBox(),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.primaryCyan),
                                items: List.generate(16, (i) => DropdownMenuItem(value: i + 1, child: Text("Channel ${i + 1}"))),
                                onChanged: (val) {
                                  if (val != null) setState(() => _midiChannel = val);
                                },
                              ),
                            ),
                            const Divider(color: AppTheme.borderSubtle),
                            ListTile(
                              title: const Text("SEQUENCER CLOCK SYNC MODE", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Master: Module outputs clock F8 | External: Accepts clock from DAW/host", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              trailing: SegmentedButton<int>(
                                segments: const [
                                  ButtonSegment(value: 0, label: Text("Master Sync", style: TextStyle(fontSize: 11))),
                                  ButtonSegment(value: 1, label: Text("External Sync", style: TextStyle(fontSize: 11))),
                                ],
                                selected: {_syncMode},
                                onSelectionChanged: (val) => setState(() => _syncMode = val.first),
                              ),
                            ),
                            const Divider(color: AppTheme.borderSubtle),
                            SwitchListTile(
                              activeThumbColor: AppTheme.primaryCyan,
                              title: const Text("Soft MIDI Through", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Merges MIDI IN stream directly into MIDI OUT stream (Default: Off)", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              value: _softThrough,
                              onChanged: (val) => setState(() => _softThrough = val),
                            ),
                            const Divider(color: AppTheme.borderSubtle),
                            SwitchListTile(
                              activeThumbColor: AppTheme.primaryCyan,
                              title: const Text("Pattern Output", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Transmit MIDI events during pattern playback (Default: Off)", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              value: _patternOutput,
                              onChanged: (val) => setState(() => _patternOutput = val),
                            ),
                            const Divider(color: AppTheme.borderSubtle),
                            SwitchListTile(
                              activeThumbColor: AppTheme.primaryCyan,
                              title: const Text("Pad Output", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Transmit MIDI notes when pads or pedals are struck (Default: On)", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              value: _padOutput,
                              onChanged: (val) => setState(() => _padOutput = val),
                            ),
                            const Divider(color: AppTheme.borderSubtle),
                            SwitchListTile(
                              activeThumbColor: AppTheme.primaryCyan,
                              title: const Text("Pad Input", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Receive external MIDI notes to trigger pad voices (Default: On)", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              value: _padInput,
                              onChanged: (val) => setState(() => _padInput = val),
                            ),
                          ],
                        ),

                        // TAB 3: UTILITY (Menu 6)
                        ListView(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryCyan.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.primaryCyan.withValues(alpha: 0.3)),
                              ),
                              child: const Text(
                                "HARDWARE LEVEL-1 MENU 6: UTILITY & SYSTEM FUNCTIONS",
                                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryCyan),
                              ),
                            ),
                            const SizedBox(height: 14),
                            ListTile(
                              title: const Text("AUTO SHUTDOWN TIME", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Automatically powers down module when untouched or idle", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              trailing: DropdownButton<int>(
                                value: _autoShutTime,
                                dropdownColor: AppTheme.surfaceLight,
                                underline: const SizedBox(),
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.primaryCyan),
                                items: List.generate(HardwareConstants.autoShutdownDurations.length, (i) => DropdownMenuItem(value: i, child: Text(HardwareConstants.autoShutdownDurations[i]))),
                                onChanged: (val) {
                                  if (val != null) setState(() => _autoShutTime = val);
                                },
                              ),
                            ),
                            const Divider(color: AppTheme.borderSubtle),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppTheme.accentRose.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.accentRose.withValues(alpha: 0.3)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Row(
                                    children: [
                                      Icon(Icons.warning_amber_rounded, color: AppTheme.accentRose, size: 20),
                                      SizedBox(width: 8),
                                      Text(
                                        "FACT SETTING (FACTORY RESET)",
                                        style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.accentRose, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  const Text(
                                    "Resets hardware to factory defaults (MIDI Notes, Trigger Settings, User Patterns 51-100, User Kits 51-100, User Songs). Factory ROM Kits (1-50) remain write-locked.",
                                    style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                                  ),
                                  const SizedBox(height: 10),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentRose, foregroundColor: Colors.white),
                                    icon: const Icon(Icons.restore, size: 14),
                                    label: const Text("Perform Fact Setting Reset", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                                    onPressed: () {
                                      showDialog(
                                        context: context,
                                        builder: (ctx) => AlertDialog(
                                          backgroundColor: AppTheme.surface,
                                          title: const Text("Confirm Fact Setting Reset"),
                                          content: const Text("Are you sure you want to restore hardware factory default settings? (No- / Yes+)"),
                                          actions: [
                                            TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text("Cancel (No-)")),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.accentRose, foregroundColor: Colors.white),
                                              onPressed: () {
                                                Navigator.of(ctx).pop();
                                                ScaffoldMessenger.of(context).showSnackBar(
                                                  const SnackBar(content: Text("Hardware Factory Reset signaled: Success!"), backgroundColor: AppTheme.accentEmerald),
                                                );
                                              },
                                              child: const Text("Confirm Reset (Yes+)"),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        // TAB 4: APP PREFERENCES
                        ListView(
                          children: [
                            SwitchListTile(
                              activeThumbColor: AppTheme.primaryCyan,
                              title: const Text("Get file info on connect", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Automatically queries hardware for resident file list on USB connect", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              value: settings.isGetFileInfo,
                              onChanged: (val) => cubit.toggleGetFileInfo(val),
                            ),
                            const Divider(color: AppTheme.borderSubtle),
                            SwitchListTile(
                              activeThumbColor: AppTheme.primaryCyan,
                              title: const Text("Cover original files directly", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Overwrites files without confirmation dialog when uploading", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              value: settings.isCoverOrg,
                              onChanged: (val) => cubit.toggleCoverOrg(val),
                            ),
                            const Divider(color: AppTheme.borderSubtle),
                            SwitchListTile(
                              activeThumbColor: AppTheme.primaryCyan,
                              title: const Text("Remember queue files on exit", style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                              subtitle: const Text("Automatically restores queued files in next session", style: TextStyle(fontSize: 11, color: AppTheme.textSecondary)),
                              value: settings.isRemKitFiles,
                              onChanged: (val) => cubit.toggleRemKitFiles(val),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
