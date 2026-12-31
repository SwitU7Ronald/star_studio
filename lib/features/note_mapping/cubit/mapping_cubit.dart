import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/midi_constants.dart';
import '../models/map_model.dart';
import '../repository/mapping_repository.dart';
import 'mapping_state.dart';

class MappingCubit extends Cubit<MappingState> {
  final IMappingRepository _repository;

  MappingCubit({IMappingRepository? repository})
      : _repository = repository ?? MappingRepository(),
        super(MappingState(currentMap: MapModel.createDefault()));

  void selectPad(int padIndex) {
    emit(state.copyWith(selectedPadIndex: padIndex));
  }

  void updatePadNote(int padIndex, int note) {
    final list = List<SinglePadMapping>.from(state.currentMap.mappings);
    final idx = list.indexWhere((m) => m.padIndex == padIndex);
    if (idx != -1) {
      list[idx] = list[idx].copyWith(midiNote: note.clamp(0, 127));
      emit(state.copyWith(
        currentMap: state.currentMap.copyWith(mappings: list),
        statusMessage: "Updated ${list[idx].padName} note to $note (${list[idx].noteName})",
      ));
    }
  }

  void loadPreset(String type) {
    final list = List<SinglePadMapping>.from(state.currentMap.mappings);
    if (type == 'gm') {
      const gmNotes = [49, 48, 45, 51, 36, 38, 42, 46, 43, 58, 57, 52, 35, 44, 39];
      for (int i = 0; i < list.length && i < gmNotes.length; i++) {
        list[i] = list[i].copyWith(midiNote: gmNotes[i]);
      }
    } else {
      for (int i = 0; i < list.length && i < MidiConstants.defaultPadNotes.length; i++) {
        list[i] = list[i].copyWith(midiNote: MidiConstants.defaultPadNotes[i]);
      }
    }
    emit(state.copyWith(
      currentMap: state.currentMap.copyWith(mappings: list),
      statusMessage: "Reset note mapping to $type default.",
    ));
  }

  void loadMap(MapModel map) {
    emit(state.copyWith(
      currentMap: map,
      statusMessage: "Loaded map file: ${map.fileName}",
    ));
  }

  Future<void> loadMapFromDisk({String? filePath}) async {
    final map = await _repository.loadMap(filePath: filePath);
    emit(state.copyWith(
      currentMap: map,
      statusMessage: "Loaded map from disk: ${map.name}",
    ));
  }

  Future<void> saveMapToDisk({String directoryPath = "Upload/Map"}) async {
    await _repository.saveMap(state.currentMap, directoryPath: directoryPath);
    emit(state.copyWith(
      statusMessage: "Saved ${state.currentMap.fileName} to disk.",
    ));
  }

  Uint8List exportMapBytes() {
    return _repository.exportMapBytes(state.currentMap);
  }

  void importMapBytes(Uint8List bytes) {
    final map = _repository.importMapBytes(bytes);
    emit(state.copyWith(
      currentMap: map,
      statusMessage: "Imported map file: ${map.name}",
    ));
  }
}

