import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/validators/model_validators.dart';
import '../models/song_model.dart';
import '../repository/song_repository.dart';
import 'song_state.dart';

class SongCubit extends Cubit<SongState> {
  final ISongRepository _repository;

  SongCubit({ISongRepository? repository})
      : _repository = repository ?? SongRepository(),
        super(SongState(currentSong: SongModel.createDefault()));

  void selectStep(int index) {
    emit(state.copyWith(selectedStepIndex: index));
  }

  void updateSongName(String name) {
    final validation = ModelValidators.validateName(name, entityType: "song");
    if (!validation.isValid) {
      emit(state.copyWith(statusMessage: validation.errorMessage));
      return;
    }
    emit(state.copyWith(
      currentSong: state.currentSong.copyWith(name: name),
      statusMessage: "Song name updated: $name",
    ));
  }

  void addStep() {
    final validation = ModelValidators.validateSongStepCount(state.currentSong.steps.length);
    if (!validation.isValid) {
      emit(state.copyWith(statusMessage: validation.errorMessage));
      return;
    }
    final steps = List<SongStep>.from(state.currentSong.steps);
    steps.add(SongStep(patternNo: 51, stepType: SongStepType.aMain, repeatCount: 2));
    emit(state.copyWith(
      currentSong: state.currentSong.copyWith(steps: steps),
      statusMessage: "Added step #${steps.length}",
    ));
  }

  void updateStep(int index, SongStep updated) {
    final steps = List<SongStep>.from(state.currentSong.steps);
    if (index >= 0 && index < steps.length) {
      steps[index] = updated;
      emit(state.copyWith(
        currentSong: state.currentSong.copyWith(steps: steps),
      ));
    }
  }

  void moveStep(int index, int delta) {
    final target = index + delta;
    final steps = List<SongStep>.from(state.currentSong.steps);
    if (index >= 0 && index < steps.length && target >= 0 && target < steps.length) {
      final tmp = steps[index];
      steps[index] = steps[target];
      steps[target] = tmp;
      emit(state.copyWith(
        currentSong: state.currentSong.copyWith(steps: steps),
        selectedStepIndex: target,
      ));
    }
  }

  void deleteStep(int index) {
    final steps = List<SongStep>.from(state.currentSong.steps);
    if (index >= 0 && index < steps.length) {
      steps.removeAt(index);
      emit(state.copyWith(
        currentSong: state.currentSong.copyWith(steps: steps),
        statusMessage: "Removed step #${index + 1}",
      ));
    }
  }

  void clearAllSteps() {
    emit(state.copyWith(
      currentSong: state.currentSong.copyWith(steps: []),
      statusMessage: "Cleared all song steps.",
    ));
  }

  void loadSong(SongModel song) {
    emit(state.copyWith(
      currentSong: song,
      statusMessage: "Loaded Song: ${song.name}",
    ));
  }

  Future<void> loadSongFromDisk(int slot, {String? filePath}) async {
    final song = await _repository.loadSong(slot, filePath: filePath);
    emit(state.copyWith(
      currentSong: song,
      statusMessage: "Loaded song from disk: ${song.name}",
    ));
  }

  Future<void> saveSongToDisk({String directoryPath = "Upload/Song"}) async {
    await _repository.saveSong(state.currentSong, directoryPath: directoryPath);
    emit(state.copyWith(
      statusMessage: "Saved Song${state.currentSong.id.toString().padLeft(3, '0')}.song to disk.",
    ));
  }

  Uint8List exportSongBytes() {
    return _repository.exportSongBytes(state.currentSong);
  }

  void importSongBytes(Uint8List bytes) {
    final song = _repository.importSongBytes(bytes);
    emit(state.copyWith(
      currentSong: song,
      statusMessage: "Imported song: ${song.name}",
    ));
  }
}

