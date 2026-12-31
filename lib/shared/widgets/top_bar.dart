import 'package:flutter/material.dart';
import '../../core/constants/midi_constants.dart';
import '../../core/services/midi_service.dart';
import '../../core/theme/app_theme.dart';
import 'midi_connection_dialog.dart';
import 'midi_monitor_dialog.dart';

class TopBar extends StatelessWidget {
  final VoidCallback onOpenSettings;

  const TopBar({
    super.key,
    required this.onOpenSettings,
  });

  @override
  Widget build(BuildContext context) {
    final midi = MidiService();

    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border, width: 1)),
      ),
      child: Row(
        children: [
          // Hardware Logo & Title
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppTheme.primaryCyan, AppTheme.accentRose],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.album_rounded, color: Colors.black, size: 18),
          ),
          const SizedBox(width: 10),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: const TextSpan(
                  children: [
                    TextSpan(
                      text: "ROCKSTAR ",
                      style: TextStyle(fontWeight: FontWeight.w900, color: AppTheme.primaryCyan, fontSize: 13.5, letterSpacing: 1.0),
                    ),
                    TextSpan(
                      text: "PAD20 PRO ADVANCED",
                      style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white, fontSize: 13.5, letterSpacing: 1.0),
                    ),
                  ],
                ),
              ),
              const Text(
                "MUSIC ASSISTANT STUDIO • PRO COMPANION",
                style: TextStyle(color: AppTheme.textMuted, fontSize: 9.5, letterSpacing: 0.6),
              ),
            ],
          ),

          const SizedBox(width: 16),

          // Hardware Safeguard Pill
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: AppTheme.primaryCyan.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primaryCyan.withValues(alpha: 0.35)),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: AppTheme.primaryCyan, size: 12),
                SizedBox(width: 5),
                Text(
                  "ROM 1-50 PROTECTED • USER 51-100",
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    color: AppTheme.primaryCyan,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),

          const Spacer(),

          // Dynamic MIDI Connection Indicator & Diagnostics Dialog Hook
          StreamBuilder<MidiConnectionMode>(
            stream: midi.onConnectionModeChanged,
            initialData: midi.connectionMode,
            builder: (context, snapshot) {
              final mode = snapshot.data ?? midi.connectionMode;
              Color color;
              String label;
              IconData icon;

              switch (mode) {
                case MidiConnectionMode.hardware:
                  color = AppTheme.accentEmerald;
                  label = "HARDWARE CONNECTED";
                  icon = Icons.usb_rounded;
                  break;
                case MidiConnectionMode.virtual:
                  color = AppTheme.accentAmber;
                  label = "VIRTUAL STUDIO MODE";
                  icon = Icons.cloud_done_rounded;
                  break;
                case MidiConnectionMode.disconnected:
                  color = AppTheme.accentRose;
                  label = "DISCONNECTED";
                  icon = Icons.usb_off_rounded;
                  break;
              }

              return Tooltip(
                message: "Click to open Octapad USB Connection & Diagnostics",
                child: InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (ctx) => const MidiConnectionDialog(),
                    );
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: color, width: 1.2),
                    ),
                    child: Row(
                      children: [
                        Icon(icon, size: 12, color: color),
                        const SizedBox(width: 5),
                        Text(
                          label,
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),

          const SizedBox(width: 8),

          // Quick Hardware Ping Button
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            ),
            icon: const Icon(Icons.sync_rounded, size: 14),
            label: const Text("Ping", style: TextStyle(fontSize: 11)),
            onPressed: () {
              midi.sendSysEx(MidiConstants.createPingPacket());
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Sent SysEx Ping to Rockstar PAD20 PRO ADVANCED."),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),

          const SizedBox(width: 6),

          // MIDI Monitor Launcher
          IconButton(
            tooltip: "MIDI Monitor",
            icon: const Icon(Icons.monitor_heart_outlined, color: AppTheme.textSecondary, size: 18),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => const MidiMonitorDialog(),
              );
            },
          ),

          // Global Hardware Menu Launcher
          IconButton(
            tooltip: "Hardware 7-Menu Settings & System Options",
            icon: const Icon(Icons.settings_outlined, color: AppTheme.primaryCyan, size: 19),
            onPressed: onOpenSettings,
          ),
        ],
      ),
    );
  }
}
