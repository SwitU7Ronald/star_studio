import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/validators/model_validators.dart';
import '../models/kit_model.dart';
import '../repository/kit_repository.dart';
import 'kit_state.dart';

class KitCubit extends Cubit<KitState> {
  final IKitRepository _repository;

  KitCubit({IKitRepository? repository})
      : _repository = repository ?? KitRepository(),
        super(KitState(currentKit: KitModel.createDefault(id: 51, name: "Indian Garba 01")));

  void selectPad(int index) {
    if (index >= 0 && index < 15) {
      emit(state.copyWith(selectedPadIndex: index));
    }
  }

  void selectLayer(int layerIndex) {
    if (layerIndex >= 0 && layerIndex < 4) {
      emit(state.copyWith(activeLayerIndex: layerIndex));
    }
  }

  void updateKitName(String name) {
    final validation = ModelValidators.validateName(name, entityType: "kit");
    if (!validation.isValid) {
      emit(state.copyWith(statusMessage: validation.errorMessage));
      return;
    }
    emit(state.copyWith(
      currentKit: state.currentKit.copyWith(name: name),
      statusMessage: "Kit name updated: $name",
    ));
  }

  void updateMasterVolume(int vol) {
    emit(state.copyWith(
      currentKit: state.currentKit.copyWith(masterVolume: vol.clamp(0, 32)),
    ));
  }

  void toggleFx(bool fxOn) {
    emit(state.copyWith(
      currentKit: state.currentKit.copyWith(fxOn: fxOn),
      statusMessage: fxOn ? "Master FX: ON" : "Master FX: OFF",
    ));
  }

  void updateFxType(int fxType) {
    emit(state.copyWith(
      currentKit: state.currentKit.copyWith(fxType: fxType.clamp(0, 7)),
      statusMessage: "Master FX Algorithm: ${KitModel.fxTypeNames[fxType.clamp(0, 7)]}",
    ));
  }

  void updateFxTime(int fxTime) {
    emit(state.copyWith(
      currentKit: state.currentKit.copyWith(fxTime: fxTime.clamp(0, 32)),
    ));
  }

  void updateFxLevel(int fxLevel) {
    emit(state.copyWith(
      currentKit: state.currentKit.copyWith(fxLevel: fxLevel.clamp(0, 32)),
    ));
  }

  void updateKitLinkMode(int mode) {
    emit(state.copyWith(
      currentKit: state.currentKit.copyWith(kitLinkMode: mode.clamp(0, 1)),
      statusMessage: mode == 0 ? "Kit Link: Pattern Auto-Sync" : "Kit Link: Manual Fixed",
    ));
  }

  void updateVoice(int voiceId, String voiceName) {
    final pads = List<PadKitConfig>.from(state.currentKit.pads);
    final target = pads[state.selectedPadIndex];
    final layers = List<LayerConfig>.from(target.layers);
    final idx = state.activeLayerIndex >= 3 ? 0 : state.activeLayerIndex;
    layers[idx] = layers[idx].copyWith(
      voiceId: voiceId,
      voiceName: voiceName,
    );
    pads[state.selectedPadIndex] = target.copyWith(layers: layers);

    emit(state.copyWith(
      currentKit: state.currentKit.copyWith(pads: pads),
      statusMessage: "Assigned Voice: $voiceName (ID: $voiceId)",
    ));
  }

  void updateVolume(int volume) {
    _updateSelectedLayer((l) => l.copyWith(volume: volume.clamp(0, 32)));
  }

  void updatePan(int pan) {
    _updateSelectedLayer((l) => l.copyWith(pan: pan.clamp(-8, 8)));
  }

  void updateReverb(int reverb) {
    _updateSelectedLayer((l) => l.copyWith(reverb: reverb.clamp(0, 32)));
  }

  void updatePitch(int pitch) {
    _updateSelectedLayer((l) => l.copyWith(pitch: pitch.clamp(-12, 12)));
  }

  void updateCurve(int curve) {
    _updateSelectedLayer((l) => l.copyWith(curve: curve.clamp(0, 29)));
  }

  void updateDecay(int decay) {
    _updateSelectedLayer((l) => l.copyWith(decay: decay.clamp(-5, 0)));
  }

  void updateRepeat(bool repeat) {
    _updateSelectedLayer((l) => l.copyWith(repeat: repeat));
  }

  void updateRepeatRate(int rate) {
    _updateSelectedLayer((l) => l.copyWith(repeatRate: rate.clamp(0, 5)));
  }

  void updateRepeatTimes(int times) {
    _updateSelectedLayer((l) => l.copyWith(repeatTimes: times.clamp(0, 8)));
  }

  void updateExclusiveGroup(int group) {
    _updateSelectedLayer((l) => l.copyWith(exclusiveGroup: group.clamp(0, 2)));
  }

  void updateVoiceMode(bool isMono) {
    _updateSelectedLayer((l) => l.copyWith(isMono: isMono));
  }

  void copyPad() {
    emit(state.copyWith(
      copiedPad: state.selectedPadConfig.copyWith(),
      statusMessage: "Copied ${state.selectedPadConfig.padName} parameters to clipboard.",
    ));
  }

  void pastePad() {
    if (state.copiedPad == null) return;
    final pads = List<PadKitConfig>.from(state.currentKit.pads);
    pads[state.selectedPadIndex] = state.copiedPad!.copyWith(
      padIndex: state.selectedPadIndex,
      padName: pads[state.selectedPadIndex].padName,
    );

    emit(state.copyWith(
      currentKit: state.currentKit.copyWith(pads: pads),
      statusMessage: "Pasted parameters into ${pads[state.selectedPadIndex].padName}.",
    ));
  }

  void loadKit(KitModel kit) {
    emit(state.copyWith(
      currentKit: kit,
      statusMessage: "Loaded Kit: ${kit.name}",
    ));
  }

  Future<void> loadKitFromDisk(int slot) async {
    final kit = await _repository.loadKit(slot);
    emit(state.copyWith(
      currentKit: kit,
      statusMessage: "Loaded Kit from disk: ${kit.name}",
    ));
  }

  Future<void> saveKitToDisk({String directoryPath = "Upload/Kit"}) async {
    await _repository.saveKit(state.currentKit, directoryPath: directoryPath);
    emit(state.copyWith(
      statusMessage: "Saved Kit${state.currentKit.id.toString().padLeft(3, '0')}.kit to disk.",
    ));
  }

  Uint8List exportKitBytes() {
    return _repository.exportKitBytes(state.currentKit);
  }

  void importKitBytes(Uint8List bytes) {
    final kit = _repository.importKitBytes(bytes);
    emit(state.copyWith(
      currentKit: kit,
      statusMessage: "Imported kit: ${kit.name}",
    ));
  }

  void _updateSelectedLayer(LayerConfig Function(LayerConfig) transform) {
    final pads = List<PadKitConfig>.from(state.currentKit.pads);
    final target = pads[state.selectedPadIndex];
    final layers = List<LayerConfig>.from(target.layers);
    final idx = state.activeLayerIndex >= 3 ? 0 : state.activeLayerIndex;
    layers[idx] = transform(layers[idx]);
    pads[state.selectedPadIndex] = target.copyWith(layers: layers);

    emit(state.copyWith(
      currentKit: state.currentKit.copyWith(pads: pads),
    ));
  }
}
