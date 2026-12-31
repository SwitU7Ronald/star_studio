import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/knob_slider.dart';

class StepPropertiesDialog extends StatefulWidget {
  final int padIndex;
  final int step;
  final int initialVelocity;
  final int initialTick;
  final void Function(int velocity, int tick) onApply;
  final VoidCallback onDelete;

  const StepPropertiesDialog({
    super.key,
    required this.padIndex,
    required this.step,
    required this.initialVelocity,
    required this.initialTick,
    required this.onApply,
    required this.onDelete,
  });

  @override
  State<StepPropertiesDialog> createState() => _StepPropertiesDialogState();
}

class _StepPropertiesDialogState extends State<StepPropertiesDialog> {
  late int _velocity;
  late int _tick;

  @override
  void initState() {
    super.initState();
    _velocity = widget.initialVelocity;
    _tick = widget.initialTick;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppTheme.border),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "STEP ${widget.step + 1} PROPERTIES",
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppTheme.primaryCyan),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, size: 18, color: AppTheme.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ParameterSlider(
                label: "NOTE VELOCITY (1 - 127)",
                value: _velocity,
                min: 1,
                max: 127,
                activeColor: AppTheme.accentEmerald,
                onChanged: (val) => setState(() => _velocity = val),
              ),
              const SizedBox(height: 12),
              ParameterSlider(
                label: "MICRO-TIMING OFFSET (0 - 191 TICKS)",
                value: _tick,
                min: 0,
                max: 191,
                activeColor: AppTheme.accentAmber,
                onChanged: (val) => setState(() => _tick = val),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.accentRose,
                      side: const BorderSide(color: AppTheme.accentRose),
                    ),
                    icon: const Icon(Icons.delete_outline, size: 16),
                    label: const Text("Delete Note"),
                    onPressed: () {
                      widget.onDelete();
                      Navigator.of(context).pop();
                    },
                  ),
                  ElevatedButton(
                    onPressed: () {
                      widget.onApply(_velocity, _tick);
                      Navigator.of(context).pop();
                    },
                    child: const Text("Apply Changes"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

