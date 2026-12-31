import 'dart:typed_data';

class MidiConstants {
  // Medeli Rockstar Manufacturer & Signature
  static const int medeliSysExHeader = 0xF0;
  static const int medeliVendorId = 0x2B;
  static const int medeliModelId = 0x20;
  static const int defaultDeviceId = 0x7F; // Broadcast
  static const int sysExEnd = 0xF7;

  // MMA Non-Real Time File Dump Sub-IDs
  static const int mmaUniversalNrt = 0x7E;
  static const int mmaFileDumpSubId = 0x07;
  static const int mmaHeaderDump = 0x01;
  static const int mmaDataPacket = 0x02;
  static const int mmaRequestDump = 0x03;

  // Handshake Status Opcodes
  static const int statusAck = 0x7F;
  static const int statusNak = 0x7E;
  static const int statusCancel = 0x7D;
  static const int statusWait = 0x7C;
  static const int statusEof = 0x7B;

  // Factory Constructor for Hardware Ping Packet
  static Uint8List createPingPacket() {
    return Uint8List.fromList([
      medeliSysExHeader,
      medeliVendorId,
      medeliModelId,
      defaultDeviceId,
      0x00,
      0x00,
      sysExEnd,
    ]);
  }

  // Rockstar PAD20 PRO ADVANCED Default 15-Zone MIDI Note Mapping
  static const List<int> defaultPadNotes = [
    49, // Pad 1: Crash Cymbal 1 (C#3)
    48, // Pad 2: High-Mid Tom (C3)
    45, // Pad 3: Low Tom (A2)
    51, // Pad 4: Ride Cymbal (D#3)
    36, // Pad 5: Bass Drum / Kick (C2)
    38, // Pad 6: Snare / Ta (D2)
    42, // Pad 7: Hi-Hat Closed (F#2)
    46, // Pad 8: Hi-Hat Open (A#2)
    43, // Ext 1 Head: Timbale High (G2)
    58, // Ext 1 Rim: Claves 2 (A#3)
    57, // Ext 2 Head: Cowbell Synth (A3)
    52, // Ext 2 Rim: Surdo 3 (E3)
    35, // Foot Pedal 1: Kick Pedal (B1)
    44, // Foot Pedal 2: Hi-Hat Control Pedal (G#2)
    39, // Split Zone: Indian Tambourine (D#2)
  ];

  static const List<String> padZoneNames = [
    "Pad 1",
    "Pad 2",
    "Pad 3",
    "Pad 4",
    "Pad 5",
    "Pad 6",
    "Pad 7",
    "Pad 8",
    "Ext 1 Head",
    "Ext 1 Rim",
    "Ext 2 Head",
    "Ext 2 Rim",
    "Kick Pedal",
    "Hi-Hat Pedal",
    "Split Zone",
  ];
}
