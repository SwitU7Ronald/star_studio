import 'package:equatable/equatable.dart';
import '../models/song_model.dart';

class SongState extends Equatable {
  final SongModel currentSong;
  final int? selectedStepIndex;
  final String? statusMessage;

  const SongState({
    required this.currentSong,
    this.selectedStepIndex,
    this.statusMessage,
  });

  SongState copyWith({
    SongModel? currentSong,
    int? selectedStepIndex,
    String? statusMessage,
  }) {
    return SongState(
      currentSong: currentSong ?? this.currentSong,
      selectedStepIndex: selectedStepIndex ?? this.selectedStepIndex,
      statusMessage: statusMessage,
    );
  }

  @override
  List<Object?> get props => [currentSong, selectedStepIndex, statusMessage];
}

