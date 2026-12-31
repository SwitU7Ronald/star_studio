import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/validators/model_validators.dart';
import '../models/pattern_model.dart';
import '../repository/sequencer_repository.dart';
import 'sequencer_state.dart';

class SequencerCubit extends Cubit<SequencerState> {
  final ISequencerRepository _repository;

  SequencerCubit({ISequencerRepository? repository})
      : _repository = repository ?? SequencerRepository(),
        super(SequencerState(currentPattern: PatternModel.createDefault()));

  void selectSegment(PatternSegmentType type) {
    emit(state.copyWith(activeSegmentType: type));
  }

  void updateTempo(int bpm) {
    emit(state.copyWith(
      currentPattern: state.currentPattern.copyWith(tempo: bpm.clamp(40, 240)),
    ));
  }

  void updatePatternName(String name) {
    final validation = ModelValidators.validateName(name, entityType: "pattern");
    if (!validation.isValid) {
      emit(state.copyWith(statusMessage: validation.errorMessage));
      return;
    }
    emit(state.copyWith(
      currentPattern: state.currentPattern.copyWith(name: name),
      statusMessage: "Pattern name updated: $name",
    ));
  }

  void toggleNote(int padIndex, int step, {int velocity = 100}) {
    final pattern = state.currentPattern.copyWith();
    final seg = pattern.getSegment(state.activeSegmentType);
    final exists = seg.hasNote(padIndex, step);

    if (!exists) {
      final validation = ModelValidators.validatePatternNoteCount(pattern.totalNotesCount);
      if (!validation.isValid) {
        emit(state.copyWith(statusMessage: validation.errorMessage));
        return;
      }
    }

    seg.toggleNote(padIndex, step, velocity: velocity);
    emit(state.copyWith(currentPattern: pattern));
  }

  void updateNoteProperties(int padIndex, int step, int velocity, int tick) {
    final pattern = state.currentPattern.copyWith();
    final seg = pattern.getSegment(state.activeSegmentType);
    final note = seg.getNote(padIndex, step);
    if (note != null) {
      note.velocity = velocity.clamp(1, 127);
      note.tick = tick.clamp(0, 191);
    } else {
      if (pattern.totalNotesCount >= ModelValidators.maxPatternNotes) {
        emit(state.copyWith(statusMessage: "The total number of notes in one pattern must be less than 300"));
        return;
      }
      seg.notes.add(NoteEvent(
        padIndex: padIndex,
        step: step,
        velocity: velocity.clamp(1, 127),
        tick: tick.clamp(0, 191),
      ));
    }
    emit(state.copyWith(
      currentPattern: pattern,
      statusMessage: "Updated step $step (Vel: $velocity, Ticks: $tick)",
    ));
  }

  void clearCurrentSegment() {
    final pattern = state.currentPattern.copyWith();
    pattern.getSegment(state.activeSegmentType).clearAll();
    emit(state.copyWith(
      currentPattern: pattern,
      statusMessage: "Cleared ${state.activeSegmentType.label} segment.",
    ));
  }

  void copySegment() {
    emit(state.copyWith(
      copiedSegment: state.activeSegment.copyWith(),
      statusMessage: "Copied ${state.activeSegmentType.label} to clipboard.",
    ));
  }

  void pasteSegment() {
    if (state.copiedSegment == null) return;
    final pattern = state.currentPattern.copyWith();
    final target = pattern.getSegment(state.activeSegmentType);
    target.clearAll();
    for (final note in state.copiedSegment!.notes) {
      target.notes.add(note.copyWith());
    }
    emit(state.copyWith(
      currentPattern: pattern,
      statusMessage: "Pasted segment into ${state.activeSegmentType.label}.",
    ));
  }

  void setPlaybackStep(int step) {
    emit(state.copyWith(currentStep: step));
  }

  void setPlaying(bool playing) {
    emit(state.copyWith(isPlaying: playing));
  }

  void loadPattern(PatternModel pattern) {
    emit(state.copyWith(
      currentPattern: pattern,
      statusMessage: "Loaded Pattern: ${pattern.name}",
    ));
  }

  Future<void> loadPatternFromDisk(int slot, {String? filePath}) async {
    final pattern = await _repository.loadPattern(slot, filePath: filePath);
    emit(state.copyWith(
      currentPattern: pattern,
      statusMessage: "Loaded pattern from disk: ${pattern.name}",
    ));
  }

  Future<void> savePatternToDisk({String directoryPath = "Upload/Ptn"}) async {
    await _repository.savePattern(state.currentPattern, directoryPath: directoryPath);
    emit(state.copyWith(
      statusMessage: "Saved Ptn${state.currentPattern.id.toString().padLeft(3, '0')}.ptn to disk.",
    ));
  }

  Uint8List exportPatternBytes() {
    return _repository.exportPatternBytes(state.currentPattern);
  }

  void importPatternBytes(Uint8List bytes) {
    final pattern = _repository.importPatternBytes(bytes);
    emit(state.copyWith(
      currentPattern: pattern,
      statusMessage: "Imported pattern: ${pattern.name}",
    ));
  }
}

