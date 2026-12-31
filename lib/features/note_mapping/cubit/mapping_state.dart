import 'package:equatable/equatable.dart';
import '../models/map_model.dart';

class MappingState extends Equatable {
  final MapModel currentMap;
  final int? selectedPadIndex;
  final String? statusMessage;

  const MappingState({
    required this.currentMap,
    this.selectedPadIndex,
    this.statusMessage,
  });

  MappingState copyWith({
    MapModel? currentMap,
    int? selectedPadIndex,
    String? statusMessage,
  }) {
    return MappingState(
      currentMap: currentMap ?? this.currentMap,
      selectedPadIndex: selectedPadIndex ?? this.selectedPadIndex,
      statusMessage: statusMessage,
    );
  }

  @override
  List<Object?> get props => [currentMap, selectedPadIndex, statusMessage];
}

