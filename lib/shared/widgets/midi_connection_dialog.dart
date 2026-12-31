import 'package:flutter/material.dart';
import '../../core/services/midi_service.dart';
import '../../core/theme/app_theme.dart';

class MidiConnectionDialog extends StatefulWidget {
  const MidiConnectionDialog({super.key});

  @override
  State<MidiConnectionDialog> createState() => _MidiConnectionDialogState();
}

class _MidiConnectionDialogState extends State<MidiConnectionDialog> {
  final _midi = MidiService();
  bool _isTesting = false;
  String? _testResult;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.border),
      ),
      title: Row(
        children: [
          Icon(
            _midi.isHardwareConnected
                ? Icons.usb_rounded
                : (_midi.connectionMode == MidiConnectionMode.virtual
                    ? Icons.cloud_done_rounded
                    : Icons.usb_off_rounded),
            color: _midi.isHardwareConnected
                ? AppTheme.accentEmerald
                : (_midi.connectionMode == MidiConnectionMode.virtual
                    ? AppTheme.accentAmber
                    : AppTheme.accentRose),
            size: 24,
          ),
          const SizedBox(width: 10),
          const Text(
            "OCTAPAD USB MIDI CONNECTION",
            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.8),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status Banner
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _midi.isHardwareConnected
                    ? AppTheme.accentEmerald.withValues(alpha: 0.1)
                    : (_midi.connectionMode == MidiConnectionMode.virtual
                        ? AppTheme.accentAmber.withValues(alpha: 0.1)
                        : AppTheme.accentRose.withValues(alpha: 0.1)),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _midi.isHardwareConnected
                      ? AppTheme.accentEmerald
                      : (_midi.connectionMode == MidiConnectionMode.virtual
                          ? AppTheme.accentAmber
                          : AppTheme.accentRose),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 5,
                    backgroundColor: _midi.isHardwareConnected
                        ? AppTheme.accentEmerald
                        : (_midi.connectionMode == MidiConnectionMode.virtual
                            ? AppTheme.accentAmber
                            : AppTheme.accentRose),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _midi.connectionMode.label.toUpperCase(),
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            color: _midi.isHardwareConnected
                                ? AppTheme.accentEmerald
                                : (_midi.connectionMode == MidiConnectionMode.virtual
                                    ? AppTheme.accentAmber
                                    : AppTheme.accentRose),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _midi.currentStatus,
                          style: const TextStyle(fontSize: 11, color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Active Ports Details
            const Text(
              "ACTIVE PORT ASSIGNMENTS:",
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.background,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppTheme.border),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.arrow_forward_rounded, size: 14, color: AppTheme.primaryCyan),
                      const SizedBox(width: 8),
                      const Text("MIDI OUT (PC → Octapad):", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text(
                        _midi.selectedOutPort?.name ?? "None",
                        style: const TextStyle(fontSize: 11, color: AppTheme.primaryCyan, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                  const Divider(color: AppTheme.border, height: 12),
                  Row(
                    children: [
                      const Icon(Icons.arrow_back_rounded, size: 14, color: AppTheme.accentAmber),
                      const SizedBox(width: 8),
                      const Text("MIDI IN (Octapad → PC):", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      const Spacer(),
                      Text(
                        _midi.selectedInPort?.name ?? "None",
                        style: const TextStyle(fontSize: 11, color: AppTheme.accentAmber, fontFamily: 'monospace'),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // Diagnostic Test Result if run
            if (_testResult != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _testResult!,
                  style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: AppTheme.textPrimary),
                ),
              ),
              const SizedBox(height: 10),
            ],

            // Guidance
            const Text(
              "• Ensure your USB cable is plugged into the Rockstar PAD20 PRO ADVANCED.\n"
              "• WinMM automatically assigns device ports upon detection.\n"
              "• While Backup or Restore is active, transfers are mutually locked to protect memory.",
              style: TextStyle(fontSize: 10.5, color: AppTheme.textMuted, height: 1.4),
            ),
          ],
        ),
      ),
      actions: [
        OutlinedButton.icon(
          icon: const Icon(Icons.refresh, size: 16),
          label: const Text("Rescan Ports", style: TextStyle(fontSize: 11)),
          onPressed: () async {
            setState(() => _isTesting = true);
            final ok = await _midi.rescanPorts();
            setState(() {
              _isTesting = false;
              _testResult = ok
                  ? "Scan complete: Found ${_midi.outputPorts.length} Out / ${_midi.inputPorts.length} In ports."
                  : "Scan complete: No physical devices found. Running in Virtual Studio Mode.";
            });
          },
        ),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.primaryCyan,
            foregroundColor: Colors.black,
          ),
          icon: _isTesting
              ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
              : const Icon(Icons.sensors, size: 16),
          label: const Text("Test Ping Handshake", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          onPressed: _isTesting
              ? null
              : () async {
                  setState(() => _isTesting = true);
                  final ok = await _midi.verifyOctapadHandshake();
                  setState(() {
                    _isTesting = false;
                    _testResult = ok
                        ? ">> Handshake SUCCESS: Rockstar PAD20 PRO ADVANCED responded to Medeli SysEx Ping."
                        : ">> Handshake FAILED: No response on active port.";
                  });
                },
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text("Close"),
        ),
      ],
    );
  }
}

