import 'dart:typed_data';
import '../validators/model_validators.dart';

enum SysexSignal {
  ack(0x7F, "ACK (Success)"),
  nak(0x7E, "NAK (Retry Packet)"),
  cancel(0x7D, "CANCEL (Transfer Aborted)"),
  wait(0x7C, "WAIT (Device Busy)"),
  eof(0x7B, "EOF (End of File)");

  final int code;
  final String description;
  const SysexSignal(this.code, this.description);
}

class SysexProtocol {
  static const int medeliMfgId = 0x2B;
  static const int medeliSubId = 0x20;
  static const int universalNonRealTime = 0x7E;
  static const int subIdFileDump = 0x07;

  static const int subIdDumpRequest = 0x01;
  static const int subIdDataPacket = 0x02;
  static const int subIdDumpHeader = 0x03;
  static const int subIdGetFileInfo = 0x04;

  // File Type Codes in Rockstar PAD20 PRO ADVANCED
  static const int fileTypeKit = 1;
  static const int fileTypePattern = 2;
  static const int fileTypeSong = 3;
  static const int fileTypeMap = 4;
  static const int fileTypeAll = 0x7F;

  // Validation & Error Handling Bounds
  static const int maxConsecutivePacketErrors = 5; // "The same packet has an error five consecutive times"
  static const Duration defaultSysExTimeout = Duration(seconds: 4); // "Download end with time over"

  // 1b. Build Get File Info / Directory Query (Queries device for resident file list)
  static Uint8List buildGetFileInfo({int fileTypeCode = fileTypeAll, int deviceId = 0x7F}) {
    return Uint8List.fromList([
      0xF0,
      universalNonRealTime,
      deviceId & 0x7F,
      subIdFileDump,
      subIdGetFileInfo,
      fileTypeCode & 0x7F,
      0xF7,
    ]);
  }

  // =========================================================================
  // HARDWARE & FIRMWARE SAFETY GUARDRAILS (ZERO RISK TO OCTAPAD HARDWARE)
  // =========================================================================
  static void validateHardwareSafety(int fileTypeCode, String fileName) {
    final validation = ModelValidators.validateFileName(fileName, fileTypeCode);
    if (!validation.isValid) {
      throw FormatException(validation.errorMessage!);
    }
  }

  // 1. Build Medeli Ping / Identity Check (Safe Status Query)
  static Uint8List buildDevicePing({int deviceId = 0x7F}) {
    return Uint8List.fromList([
      0xF0,
      medeliMfgId,
      medeliSubId,
      deviceId & 0x7F,
      0x00,
      0x00,
      0xF7,
    ]);
  }

  // 2. Build Handshake Response (ACK, NAK, CANCEL, WAIT, EOF)
  static Uint8List buildHandshake(SysexSignal signal, {int deviceId = 0x7F, int packetNumber = 0}) {
    return Uint8List.fromList([
      0xF0,
      universalNonRealTime,
      deviceId & 0x7F,
      signal.code,
      packetNumber & 0x7F,
      0xF7,
    ]);
  }

  // 3. Build File Dump Request (PC asks Pad to send a file - Read Only, 100% Safe)
  static Uint8List buildDumpRequest({
    required int fileTypeCode,
    required String fileName,
    int deviceId = 0x7F,
  }) {
    final bytes = <int>[
      0xF0,
      universalNonRealTime,
      deviceId & 0x7F,
      subIdFileDump,
      subIdDumpRequest,
      fileTypeCode & 0x7F,
    ];

    for (int charCode in fileName.codeUnits) {
      bytes.add(charCode & 0x7F);
    }
    bytes.add(0xF7);

    return Uint8List.fromList(bytes);
  }

  // 4. Build File Dump Header (Initiates upload/download)
  static Uint8List buildDumpHeader({
    required int fileTypeCode,
    required String fileName,
    required int fileSizeBytes,
    int deviceId = 0x7F,
  }) {
    // Hardware Safety Check before transmission
    validateHardwareSafety(fileTypeCode, fileName);

    final bytes = <int>[
      0xF0,
      universalNonRealTime,
      deviceId & 0x7F,
      subIdFileDump,
      subIdDumpHeader,
      fileTypeCode & 0x7F,
      fileSizeBytes & 0x7F,
      (fileSizeBytes >> 7) & 0x7F,
      (fileSizeBytes >> 14) & 0x7F,
      (fileSizeBytes >> 21) & 0x7F,
    ];

    for (int charCode in fileName.codeUnits) {
      bytes.add(charCode & 0x7F);
    }
    bytes.add(0xF7);

    return Uint8List.fromList(bytes);
  }

  // 5. Build 64-Byte Data Packet with XOR Checksum
  static Uint8List buildDataPacket({
    required int packetNumber,
    required Uint8List payload64Bytes,
    int deviceId = 0x7F,
  }) {
    final bytes = <int>[
      0xF0,
      universalNonRealTime,
      deviceId & 0x7F,
      subIdFileDump,
      subIdDataPacket,
      packetNumber & 0x7F,
    ];

    int checksum = 0;
    for (int byte in payload64Bytes) {
      final safeByte = byte & 0x7F;
      bytes.add(safeByte);
      checksum ^= safeByte;
    }

    bytes.add(checksum & 0x7F);
    bytes.add(0xF7);

    return Uint8List.fromList(bytes);
  }

  // 6. Packetize a file into a list of 64-byte SysEx packets
  static List<Uint8List> packetizeFile(Uint8List fileBytes, {int deviceId = 0x7F}) {
    final packets = <Uint8List>[];
    int offset = 0;
    int packetNum = 1;

    while (offset < fileBytes.length) {
      final end = (offset + 64 > fileBytes.length) ? fileBytes.length : offset + 64;
      final slice = fileBytes.sublist(offset, end);
      packets.add(buildDataPacket(
        packetNumber: packetNum & 0x7F,
        payload64Bytes: slice,
        deviceId: deviceId,
      ));
      offset += 64;
      packetNum++;
      if (packetNum > 127) packetNum = 1;
    }

    return packets;
  }

  // 7. Reassemble payload chunks into a single file buffer
  static Uint8List reassemblePayloads(List<Uint8List> payloads) {
    int totalLen = payloads.fold(0, (sum, p) => sum + p.length);
    final result = Uint8List(totalLen);
    int offset = 0;
    for (final p in payloads) {
      result.setRange(offset, offset + p.length, p);
      offset += p.length;
    }
    return result;
  }

  // Parse an incoming SysEx Message
  static Map<String, dynamic>? parseMessage(Uint8List msg) {
    if (msg.length < 5 || msg.first != 0xF0 || msg.last != 0xF7) {
      return null;
    }

    // Ping response from Rockstar PAD20 PRO ADVANCED
    if (msg.length >= 7 && msg[1] == medeliMfgId && msg[2] == medeliSubId) {
      return {
        'type': 'ping_response',
        'deviceId': msg[3],
        'status': msg[4] == 0x7F ? 'ready' : 'busy',
        'raw': msg,
      };
    }

    // MMA Non-Real Time Handshake or Data
    if (msg[1] == universalNonRealTime) {
      final deviceId = msg[2];
      final opcode = msg[3];

      for (var sig in SysexSignal.values) {
        if (sig.code == opcode) {
          return {
            'type': 'handshake',
            'signal': sig,
            'deviceId': deviceId,
            'packetNumber': msg.length > 4 ? msg[4] : 0,
            'raw': msg,
          };
        }
      }

      if (opcode == subIdFileDump && msg.length > 4) {
        final subCommand = msg[4];
        if (subCommand == subIdDumpHeader) {
          return {
            'type': 'dump_header',
            'deviceId': deviceId,
            'fileTypeCode': msg[5],
            'raw': msg,
          };
        } else if (subCommand == subIdDataPacket) {
          final packetNum = msg[5];
          final payload = msg.sublist(6, msg.length - 2);
          final receivedChecksum = msg[msg.length - 2];

          int calculatedChecksum = 0;
          for (var b in payload) {
            calculatedChecksum ^= b;
          }

          final isValid = (calculatedChecksum & 0x7F) == receivedChecksum;
          return {
            'type': 'data_packet',
            'deviceId': deviceId,
            'packetNumber': packetNum,
            'payload': payload,
            'checksumValid': isValid,
            'raw': msg,
          };
        }
      }
    }

    return {'type': 'unknown_sysex', 'raw': msg};
  }
}

