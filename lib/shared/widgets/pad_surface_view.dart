import 'package:flutter/material.dart';
import '../../core/services/audio_engine.dart';
import '../../core/theme/app_theme.dart';
import '../../features/kit_editor/models/kit_model.dart';
import '../../features/note_mapping/models/map_model.dart';
import '../models/pad_definition.dart';

class PadSurfaceView extends StatefulWidget {
  final int selectedPadIndex;
  final ValueChanged<int> onPadSelected;
  final KitModel currentKit;
  final MapModel currentMap;
  final bool isCompact;

  const PadSurfaceView({
    super.key,
    required this.selectedPadIndex,
    required this.onPadSelected,
    required this.currentKit,
    required this.currentMap,
    this.isCompact = false,
  });

  @override
  State<PadSurfaceView> createState() => _PadSurfaceViewState();
}

class _PadSurfaceViewState extends State<PadSurfaceView> {
  int? _lastHitPad;

  void _triggerPad(int padIndex, {int velocity = 110}) {
    widget.onPadSelected(padIndex);
    setState(() => _lastHitPad = padIndex);
    AudioEngine().playPadSound(padIndex, velocity: velocity);

    Future.delayed(const Duration(milliseconds: 140), () {
      if (mounted && _lastHitPad == padIndex) {
        setState(() => _lastHitPad = null);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.grid_view_rounded, color: AppTheme.primaryCyan, size: 16),
              const SizedBox(width: 8),
              const Text(
                "HARDWARE PAD MATRIX (15 ZONES)",
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: 0.8, color: AppTheme.textPrimary),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.primaryCyan.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  "CLICK TO AUDITION",
                  style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppTheme.primaryCyan),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Main 8 Pads (2 rows of 4)
          Expanded(
            flex: 3,
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      _buildMainPad(0),
                      const SizedBox(width: 6),
                      _buildMainPad(1),
                      const SizedBox(width: 6),
                      _buildMainPad(2),
                      const SizedBox(width: 6),
                      _buildMainPad(3),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Row(
                    children: [
                      _buildMainPad(4),
                      const SizedBox(width: 6),
                      _buildMainPad(5),
                      const SizedBox(width: 6),
                      _buildMainPad(6),
                      const SizedBox(width: 6),
                      _buildMainPad(7),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            "EXTERNAL TRIGGERS & FOOT PEDALS",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 9.5, letterSpacing: 0.6, color: AppTheme.textSecondary),
          ),
          const SizedBox(height: 4),

          // Auxiliary 7 Triggers
          SizedBox(
            height: 56,
            child: Row(
              children: [
                _buildAuxPad(8),
                const SizedBox(width: 5),
                _buildAuxPad(9),
                const SizedBox(width: 5),
                _buildAuxPad(10),
                const SizedBox(width: 5),
                _buildAuxPad(11),
                const SizedBox(width: 5),
                _buildAuxPad(12),
                const SizedBox(width: 5),
                _buildAuxPad(13),
                const SizedBox(width: 5),
                _buildAuxPad(14),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainPad(int padIndex) {
    final def = PadDefinition.byIndex(padIndex);
    final isSelected = widget.selectedPadIndex == padIndex;
    final isHit = _lastHitPad == padIndex;

    final padConfig = widget.currentKit.pads.length > padIndex
        ? widget.currentKit.pads[padIndex]
        : null;
    final primaryLayer = padConfig?.primaryLayer;
    final mapping = widget.currentMap.mappings.length > padIndex
        ? widget.currentMap.mappings[padIndex]
        : null;

    final noteName = mapping != null ? mapping.noteName : def.defaultMidiNote.toString();
    final voiceName = primaryLayer?.voiceName ?? "Standard Voice";
    final volume = primaryLayer?.volume ?? 28;

    return Expanded(
      child: GestureDetector(
        onTap: () => _triggerPad(padIndex, velocity: 110),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 6),
          decoration: BoxDecoration(
            color: isHit
                ? AppTheme.accentRose.withValues(alpha: 0.35)
                : (isSelected ? AppTheme.padSurfaceSelected : AppTheme.padSurface),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isHit
                  ? AppTheme.accentRose
                  : (isSelected ? AppTheme.primaryCyan : AppTheme.padBorder),
              width: isSelected || isHit ? 1.8 : 1.0,
            ),
            boxShadow: isHit
                ? [
                    const BoxShadow(
                      color: AppTheme.padHitGlow,
                      blurRadius: 14,
                      spreadRadius: 2,
                    )
                  ]
                : (isSelected
                    ? [
                        const BoxShadow(
                          color: AppTheme.padActiveGlow,
                          blurRadius: 8,
                          spreadRadius: 1,
                        )
                      ]
                    : []),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    def.shortLabel,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 10.5,
                      color: isSelected ? AppTheme.primaryCyan : AppTheme.textPrimary,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 1),
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Text(
                      noteName,
                      style: const TextStyle(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.accentAmber,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),
              Text(
                voiceName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w600, color: AppTheme.textPrimary),
              ),
              ClipRRect(
                borderRadius: BorderRadius.circular(2),
                child: LinearProgressIndicator(
                  value: volume / 32.0,
                  backgroundColor: AppTheme.border,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.accentEmerald),
                  minHeight: 2.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAuxPad(int padIndex) {
    final def = PadDefinition.byIndex(padIndex);
    final isSelected = widget.selectedPadIndex == padIndex;
    final isHit = _lastHitPad == padIndex;

    final mapping = widget.currentMap.mappings.length > padIndex
        ? widget.currentMap.mappings[padIndex]
        : null;
    final noteName = mapping != null ? mapping.noteName : def.defaultMidiNote.toString();

    return Expanded(
      child: GestureDetector(
        onTap: () => _triggerPad(padIndex, velocity: 105),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: isHit
                ? AppTheme.accentRose.withValues(alpha: 0.35)
                : (isSelected ? AppTheme.padSurfaceAuxSelected : AppTheme.padSurfaceSubtle),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isHit
                  ? AppTheme.accentRose
                  : (isSelected ? AppTheme.primaryCyan : AppTheme.border),
              width: isSelected || isHit ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                def.shortLabel,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 8.5, color: AppTheme.primaryCyan),
              ),
              const SizedBox(height: 2),
              Text(
                noteName,
                style: const TextStyle(fontSize: 8, color: AppTheme.accentAmber, fontFamily: 'monospace'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
