import 'package:equatable/equatable.dart';
import '../models/kit_model.dart';

class KitState extends Equatable {
  final KitModel currentKit;
  final int selectedPadIndex;
  final int activeLayerIndex; // 0: L1, 1: L2, 2: L3, 3: ALL / Bank
  final PadKitConfig? copiedPad;
  final String? statusMessage;

  const KitState({
    required this.currentKit,
    this.selectedPadIndex = 4, // Default to Pad 5
    this.activeLayerIndex = 0,
    this.copiedPad,
    this.statusMessage,
  });

  PadKitConfig get selectedPadConfig => currentKit.pads[selectedPadIndex];
  LayerConfig get selectedLayerConfig {
    final idx = activeLayerIndex >= 3 ? 0 : activeLayerIndex;
    return selectedPadConfig.layers[idx];
  }

  KitState copyWith({
    KitModel? currentKit,
    int? selectedPadIndex,
    int? activeLayerIndex,
    PadKitConfig? copiedPad,
    bool clearCopiedPad = false,
    String? statusMessage,
  }) {
    return KitState(
      currentKit: currentKit ?? this.currentKit,
      selectedPadIndex: selectedPadIndex ?? this.selectedPadIndex,
      activeLayerIndex: activeLayerIndex ?? this.activeLayerIndex,
      copiedPad: clearCopiedPad ? null : (copiedPad ?? this.copiedPad),
      statusMessage: statusMessage,
    );
  }

  @override
  List<Object?> get props => [
        currentKit,
        selectedPadIndex,
        activeLayerIndex,
        copiedPad,
        statusMessage,
      ];
}
