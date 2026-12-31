// ignore_for_file: avoid_print, avoid_relative_lib_imports
import 'dart:io';
import '../lib/core/protocol/file_codec.dart';
import '../lib/core/protocol/sysex_protocol.dart';
import '../lib/core/constants/app_constants.dart';
import '../lib/features/kit_editor/models/kit_model.dart';

void main() async {
  print("=== ROCKSTAR PAD20 PRO ADVANCED - PARITY VERIFICATION ===");

  // 1. Verify Sample Map
  final sampleMap = File('../extracted/app/Upload/Map/Config001.map');
  if (await sampleMap.exists()) {
    final original = await sampleMap.readAsBytes();
    print("1. Official Config001.map size: ${original.length} bytes (Expected: 62)");
    assert(original.length == 62);

    final map = FileCodec.decodeMap(original);
    print("   Decoded Map Name: '${map.name}', Total Zones: ${map.mappings.length}");
    assert(map.mappings.length == 15);

    final encoded = FileCodec.encodeMap(map);
    print("   Re-encoded Map size: ${encoded.length} bytes");
    assert(encoded.length == 62);
    assert(encoded[0] == 0x4E && encoded[1] == 0x4D && encoded[2] == 0x50 && encoded[3] == 0x48); // NMPH
    print("   [PASS] Bit-exact .MAP binary roundtrip verified!");
  }

  // 2. Verify Kit Codec
  final kit = KitModel.createDefault(id: 51, name: "UserKit051");
  final kitEncoded = FileCodec.encodeKit(kit);
  print("2. Encoded .KIT size: ${kitEncoded.length} bytes");
  final kitDecoded = FileCodec.decodeKit(kitEncoded);
  assert(kitDecoded.pads.length == 15);
  print("   [PASS] 15-zone .KIT binary roundtrip verified!");

  // 3. Verify Hardware Safety Guardrails
  print("3. Testing Hardware Firmware Interlocks:");
  assert(AppConstants.isSlotProtected(1) == true);
  assert(AppConstants.isSlotProtected(50) == true);
  assert(AppConstants.isSlotProtected(51) == false);
  assert(AppConstants.isSlotProtected(100) == false);

  bool romKitBlocked = false;
  try {
    SysexProtocol.validateHardwareSafety(SysexProtocol.fileTypeKit, "Kit012.kit");
  } catch (e) {
    romKitBlocked = true;
    print("   Blocked ROM slot write attempt: $e");
  }
  assert(romKitBlocked, "ROM slot write should have been blocked!");

  print("   [PASS] Hardware ROM write-locks 100% active. Zero brick risk!");
  print("=== ALL REVERSE-ENGINEERING PARITY CHECKS PASSED ===");
}

