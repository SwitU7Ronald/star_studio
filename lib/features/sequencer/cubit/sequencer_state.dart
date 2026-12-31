import 'package:equatable/equatable.dart';
import '../models/pattern_model.dart';

class SequencerState extends Equatable {
  final PatternModel currentPattern;
  final PatternSegmentType activeSegmentType;
  final bool isPlaying;
  final int currentStep;
  final SegmentData? copiedSegment;
  final String? statusMessage;

  const SequencerState({
    required this.currentPattern,
    this.activeSegmentType = PatternSegmentType.aMain,
    this.isPlaying = false,
    this.currentStep = 0,
    this.copiedSegment,
    this.statusMessage,
  });

  SegmentData get activeSegment => currentPattern.getSegment(activeSegmentType);

  SequencerState copyWith({
    PatternModel? currentPattern,
    PatternSegmentType? activeSegmentType,
    bool? isPlaying,
    int? currentStep,
    SegmentData? copiedSegment,
    String? statusMessage,
  }) {
    return SequencerState(
      currentPattern: currentPattern ?? this.currentPattern,
      activeSegmentType: activeSegmentType ?? this.activeSegmentType,
      isPlaying: isPlaying ?? this.isPlaying,
      currentStep: currentStep ?? this.currentStep,
      copiedSegment: copiedSegment ?? this.copiedSegment,
      statusMessage: statusMessage,
    );
  }

  @override
  List<Object?> get props => [
        currentPattern,
        activeSegmentType,
        isPlaying,
        currentStep,
        copiedSegment,
        statusMessage,
      ];
}

