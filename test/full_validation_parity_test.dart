// ignore_for_file: avoid_print, avoid_relative_lib_imports
import 'dart:typed_data';
import '../lib/core/validators/model_validators.dart';
import '../lib/core/protocol/file_codec.dart';
import '../lib/core/protocol/sysex_protocol.dart';
import '../lib/features/kit_editor/models/kit_model.dart';
import '../lib/features/sequencer/models/pattern_model.dart';

void main() async {
  print("============================================================");
  print(" ROCKSTAR PAD20 PRO ADVANCED - 100% VALIDATION PARITY TEST ");
  print("============================================================");

  int passed = 0;
  int failed = 0;

  void check(String name, bool condition, [String? detail]) {
    if (condition) {
      print("  [PASS] $name");
      passed++;
    } else {
      print("  [FAIL] $name: ${detail ?? 'assertion failed'}");
      failed++;
    }
  }

  // --- 1. NAME VALIDATIONS ---
  print("\n--- 1. Name Formatting Rules ---");
  final validName = ModelValidators.validateName("Garba-01_!", entityType: "kit");
  check("Valid alphanumeric with 5 special chars", validName.isValid);

  final emptyName = ModelValidators.validateName("", entityType: "kit");
  check("Reject empty name", !emptyName.isValid && emptyName.errorMessage!.contains("must not be null"));

  final invalidChars = ModelValidators.validateName("Garba#@%", entityType: "kit");
  check("Reject invalid special characters", !invalidChars.isValid && invalidChars.errorMessage!.contains("special characters"));

  final longName = ModelValidators.validateName("ThisNameIsWayTooLongForFile", entityType: "kit");
  check("Reject name > 12 characters", !longName.isValid);

  // --- 2. PARAMETER RANGE VALIDATIONS ---
  print("\n--- 2. Parameter Range Limits ---");
  check("Kit volume 0 valid", ModelValidators.validateKitVolume(0).isValid);
  check("Kit volume 32 valid", ModelValidators.validateKitVolume(32).isValid);
  check("Kit volume 33 rejected", !ModelValidators.validateKitVolume(33).isValid);

  check("Pitch -12 valid (Full Octave Down)", ModelValidators.validatePitch(-12).isValid);
  check("Pitch +12 valid (Full Octave Up)", ModelValidators.validatePitch(12).isValid);
  check("Pitch -13 rejected", !ModelValidators.validatePitch(-13).isValid);
  check("Pitch +13 rejected", !ModelValidators.validatePitch(13).isValid);

  check("MIDI note 0 valid", ModelValidators.validateMidiNote(0).isValid);
  check("MIDI note 127 valid", ModelValidators.validateMidiNote(127).isValid);
  check("MIDI note 128 rejected", !ModelValidators.validateMidiNote(128).isValid);

  // --- 3. HARDWARE CEILING VALIDATIONS ---
  print("\n--- 3. Hardware Memory Limits ---");
  check("Pattern 298 notes valid", ModelValidators.validatePatternNoteCount(298).isValid);
  check("Pattern 299 notes blocked", !ModelValidators.validatePatternNoteCount(299).isValid);
  check("Pattern 300 notes blocked", !ModelValidators.validatePatternNoteCount(300).isValid);

  check("Song 127 steps valid", ModelValidators.validateSongStepCount(127).isValid);
  check("Song 128 steps blocked", !ModelValidators.validateSongStepCount(128).isValid);

  check("Fill insert beat 127 valid", ModelValidators.validateFillInsertTime(127, 0, isSegmentA: false).isValid);
  check("Fill insert beat 128 blocked", !ModelValidators.validateFillInsertTime(128, 0, isSegmentA: false).isValid);
  check("Fill insert 001:000 on Segment A blocked", !ModelValidators.validateFillInsertTime(1, 0, isSegmentA: true).isValid);

  // --- 4. FILE NAME & SAFETY GUARDRAILS ---
  print("\n--- 4. File Name Format & Firmware Safety ---");
  check("Kit051.kit user slot valid", ModelValidators.validateFileName("Kit051.kit", 1).isValid);
  check("Kit100.kit user slot valid", ModelValidators.validateFileName("Kit100.kit", 1).isValid);
  check("Kit010.kit factory ROM blocked", !ModelValidators.validateFileName("Kit010.kit", 1).isValid);
  check("Kit050.kit factory ROM blocked", !ModelValidators.validateFileName("Kit050.kit", 1).isValid);
  check("Kit101.kit out of range blocked", !ModelValidators.validateFileName("Kit101.kit", 1).isValid);

  check("Ptn051.ptn user slot valid", ModelValidators.validateFileName("Ptn051.ptn", 2).isValid);
  check("Ptn015.ptn factory preset blocked", !ModelValidators.validateFileName("Ptn015.ptn", 2).isValid);

  check("Song001.song valid", ModelValidators.validateFileName("Song001.song", 3).isValid);
  check("Song100.song valid", ModelValidators.validateFileName("Song100.song", 3).isValid);
  check("Song101.song blocked", !ModelValidators.validateFileName("Song101.song", 3).isValid);

  check("Config001.map valid", ModelValidators.validateFileName("Config001.map", 4).isValid);
  check("InvalidName.map blocked", !ModelValidators.validateFileName("MyNotes.map", 4).isValid);

  // --- 5. BINARY CODEC ROUNDTRIP WITH PITCH -12..+12 ---
  print("\n--- 5. Binary Codec Parity ---");
  final kit = KitModel.createDefault(id: 55, name: "PitchOctave");
  kit.pads[0].primaryLayer.pitch = -12;
  kit.pads[1].primaryLayer.pitch = 12;

  final encodedKit = FileCodec.encodeKit(kit);
  final decodedKit = FileCodec.decodeKit(encodedKit);
  check("Kit Codec preserves pitch -12 semitones", decodedKit.pads[0].primaryLayer.pitch == -12);
  check("Kit Codec preserves pitch +12 semitones", decodedKit.pads[1].primaryLayer.pitch == 12);

  // --- 6. EMPTY FILE REJECTION ---
  print("\n--- 6. Empty File Rejection ---");
  bool emptyKitCaught = false;
  try {
    FileCodec.decodeKit(Uint8List(0));
  } catch (e) {
    emptyKitCaught = e.toString().contains("The file is an empty file");
  }
  check("Empty .kit rejected with exact legacy error", emptyKitCaught);

  bool emptyMapCaught = false;
  try {
    FileCodec.decodeMap(Uint8List(0));
  } catch (e) {
    emptyMapCaught = e.toString().contains("The file is an empty file");
  }
  check("Empty .map rejected with exact legacy error", emptyMapCaught);

  // --- 7. HARDWARE EVENT OVERFLOW ENFORCEMENT ---
  print("\n--- 7. Hardware Event Overflow Enforcement ---");
  final overflowPattern = PatternModel(id: 51, name: "OverflowPtn");
  // Insert 300 notes
  for (int i = 0; i < 300; i++) {
    overflowPattern.aMain.notes.add(NoteEvent(padIndex: i % 15, step: i % 16));
  }
  bool overflowCaught = false;
  try {
    FileCodec.encodePattern(overflowPattern);
  } catch (e) {
    overflowCaught = e.toString().contains("less than 300");
  }
  check("Encoder blocks pattern >= 300 notes", overflowCaught);

  // --- 8. SYSEX CONSTANTS ---
  print("\n--- 8. SysEx Protocol Bounds ---");
  check("Max consecutive packet errors is exactly 5", SysexProtocol.maxConsecutivePacketErrors == 5);

  print("\n============================================================");
  print(" RESULTS: $passed PASSED, $failed FAILED");
  print("============================================================");
  assert(failed == 0, "All validation parity tests must pass!");
}
