import 'package:flutter/material.dart';
import '../../core/services/midi_service.dart';
import '../../core/theme/app_theme.dart';

class MidiMonitorDialog extends StatefulWidget {
  const MidiMonitorDialog({super.key});

  @override
  State<MidiMonitorDialog> createState() => _MidiMonitorDialogState();
}

class _MidiMonitorDialogState extends State<MidiMonitorDialog> {
  final List<String> _logs = [];
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _logs.add("--- Rockstar PAD20 PRO ADVANCED: MIDI & SysEx Monitor Active ---");
    MidiService().onMidiLog.listen((log) {
      if (mounted) {
        setState(() {
          final timestamp = DateTime.now().toIso8601String().substring(11, 19);
          _logs.add("[$timestamp] $log");
        });
        _scrollToBottom();
      }
    });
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
    return Dialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720, maxHeight: 520),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.terminal, color: AppTheme.primaryCyan),
                      SizedBox(width: 8),
                      Text(
                        "HARDWARE MIDI & SYSEX MONITOR",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppTheme.primaryCyan),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      TextButton.icon(
                        icon: const Icon(Icons.clear_all, size: 16),
                        label: const Text("Clear Log"),
                        onPressed: () => setState(() => _logs.clear()),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                        onPressed: () => Navigator.of(context).pop(),
                      )
                    ],
                  )
                ],
              ),
              const SizedBox(height: 12),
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
                    itemCount: _logs.length,
                    itemBuilder: (context, idx) {
                      final line = _logs[idx];
                      Color col = AppTheme.textSecondary;
                      if (line.contains("TX")) col = AppTheme.primaryCyan;
                      if (line.contains("RX")) col = AppTheme.accentEmerald;
                      if (line.contains("Error") || line.contains("SECURITY")) col = AppTheme.accentRose;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Text(
                          line,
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
          ),
        ),
      ),
    );
  }
}

