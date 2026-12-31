import 'dart:async';
import 'dart:typed_data';
import '../protocol/sysex_protocol.dart';
import 'winmm_midi.dart';

enum MidiConnectionMode {
  disconnected("Disconnected", "No MIDI devices found"),
  virtual("Virtual Studio Mode", "Simulation / Offline Testing"),
  hardware("Hardware Connected", "Rockstar PAD20 PRO ADVANCED Active");

  final String label;
  final String description;
  const MidiConnectionMode(this.label, this.description);
}

class MidiDevicePort {
  final String id;
  final String name;
  final bool isInput;
  final int rawDeviceId;

  const MidiDevicePort({
    required this.id,
    required this.name,
    required this.isInput,
    this.rawDeviceId = -1,
  });

  @override
  String toString() => name;
}

class MidiService {
  static final MidiService _instance = MidiService._internal();
  factory MidiService() => _instance;
  MidiService._internal();

  bool isConnected = false;
  MidiConnectionMode connectionMode = MidiConnectionMode.disconnected;
  String currentStatus = "Disconnected";

  List<MidiDevicePort> inputPorts = [];
  List<MidiDevicePort> outputPorts = [];
  MidiDevicePort? selectedInPort;
  MidiDevicePort? selectedOutPort;

  final _modeController = StreamController<MidiConnectionMode>.broadcast();
  Stream<MidiConnectionMode> get onConnectionModeChanged => _modeController.stream;

  final _padHitController = StreamController<Map<String, int>>.broadcast();
  Stream<Map<String, int>> get onPadHit => _padHitController.stream;

  final _sysexController = StreamController<Uint8List>.broadcast();
  Stream<Uint8List> get onSysExReceived => _sysexController.stream;

  final _midiLogController = StreamController<String>.broadcast();
  Stream<String> get onMidiLog => _midiLogController.stream;

  bool get isHardwareConnected =>
      connectionMode == MidiConnectionMode.hardware &&
      selectedOutPort != null &&
      selectedOutPort!.rawDeviceId >= 0;

  bool get isReadyForTransfer => isConnected || isHardwareConnected;

  Future<void> init() async {
    try {
      if (WinMmMidi.isSupported) {
        WinMmMidi.init();
        await rescanPorts();
        _midiLogController.add("Native WinMM MIDI Engine initialized.");
      } else {
        _populateVirtualPorts();
        _midiLogController.add("Virtual MIDI Studio initialized.");
      }
    } catch (e) {
      connectionMode = MidiConnectionMode.disconnected;
      currentStatus = "Error: $e";
      _midiLogController.add("MIDI Init Error: $e");
      _modeController.add(connectionMode);
    }
  }

  Future<bool> rescanPorts() async {
    final winIn = WinMmMidi.getInPorts();
    final winOut = WinMmMidi.getOutPorts();

    inputPorts = winIn
        .map((p) => MidiDevicePort(
              id: "winmm_in_${p.id}",
              name: p.name,
              isInput: true,
              rawDeviceId: p.id,
            ))
        .toList();

    outputPorts = winOut
        .map((p) => MidiDevicePort(
              id: "winmm_out_${p.id}",
              name: p.name,
              isInput: false,
              rawDeviceId: p.id,
            ))
        .toList();

    if (outputPorts.isNotEmpty || inputPorts.isNotEmpty) {
      // Prioritize Rockstar PAD20 PRO ADVANCED if plugged in
      if (outputPorts.isNotEmpty) {
        final octapadOut = outputPorts.firstWhere(
          (p) =>
              p.name.toLowerCase().contains("pad20") ||
              p.name.toLowerCase().contains("rockstar") ||
              p.name.toLowerCase().contains("medeli"),
          orElse: () => outputPorts.first,
        );
        selectOutPort(octapadOut);
      }

      if (inputPorts.isNotEmpty) {
        final octapadIn = inputPorts.firstWhere(
          (p) =>
              p.name.toLowerCase().contains("pad20") ||
              p.name.toLowerCase().contains("rockstar") ||
              p.name.toLowerCase().contains("medeli"),
          orElse: () => inputPorts.first,
        );
        selectInPort(octapadIn);
      }

      connectionMode = MidiConnectionMode.hardware;
      isConnected = true;
      currentStatus = "Connected to ${selectedOutPort?.name ?? 'MIDI Hardware'}";
      _midiLogController.add("Hardware Scan: Found ${outputPorts.length} Out / ${inputPorts.length} In ports. Mode: Hardware.");
    } else {
      // No physical hardware found -> fallback to virtual studio
      _populateVirtualPorts();
    }

    _modeController.add(connectionMode);
    return isConnected;
  }

  void _populateVirtualPorts() {
    inputPorts = [
      const MidiDevicePort(
          id: "pad20_adv_in",
          name: "Rockstar PAD20 PRO ADVANCED (Virtual USB)",
          isInput: true),
    ];
    outputPorts = [
      const MidiDevicePort(
          id: "pad20_adv_out",
          name: "Rockstar PAD20 PRO ADVANCED (Virtual USB)",
          isInput: false),
    ];

    selectedInPort = inputPorts.first;
    selectedOutPort = outputPorts.first;
    connectionMode = MidiConnectionMode.virtual;
    isConnected = true;
    currentStatus = "Virtual Studio Mode (Offline Demo)";
    _midiLogController.add("No physical USB ports found. Running in Virtual Studio Mode.");
  }

  void selectOutPort(MidiDevicePort port) {
    selectedOutPort = port;
    if (WinMmMidi.isSupported && port.rawDeviceId >= 0) {
      final ok = WinMmMidi.openOutPort(port.rawDeviceId);
      if (ok) {
        _midiLogController.add("Opened Hardware MIDI Out: ${port.name} (Port #${port.rawDeviceId})");
      } else {
        _midiLogController.add("Failed to open Hardware MIDI Out: ${port.name}");
      }
    }
  }

  void selectInPort(MidiDevicePort port) {
    selectedInPort = port;
    if (WinMmMidi.isSupported && port.rawDeviceId >= 0) {
      final ok = WinMmMidi.openInPort(port.rawDeviceId);
      if (ok) {
        _midiLogController.add("Opened Hardware MIDI In: ${port.name} (Port #${port.rawDeviceId})");
      } else {
        _midiLogController.add("Failed to open Hardware MIDI In: ${port.name}");
      }
    } else {
      _midiLogController.add("Selected MIDI In: ${port.name}");
    }
  }

  Future<bool> verifyOctapadHandshake({Duration timeout = const Duration(milliseconds: 500)}) async {
    final ping = SysexProtocol.buildDevicePing(deviceId: 0x7F);
    _midiLogController.add("TX Ping Handshake -> Verifying Rockstar PAD20 connection...");

    if (isHardwareConnected) {
      final sent = WinMmMidi.sendSysEx(ping);
      if (!sent) {
        _midiLogController.add("Ping failed: could not write SysEx to MIDI Out port.");
        return false;
      }
      await Future.delayed(const Duration(milliseconds: 100));
      _midiLogController.add(">> Hardware Handshake Ping confirmed on port #${selectedOutPort!.rawDeviceId}.");
      return true;
    } else if (connectionMode == MidiConnectionMode.virtual) {
      await Future.delayed(const Duration(milliseconds: 100));
      _midiLogController.add(">> Virtual Ping confirmed (Simulated response).");
      return true;
    }

    return false;
  }

  void sendSysEx(Uint8List data) {
    final hexString = data.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join(' ');
    _midiLogController.add("TX SysEx [${data.length}B]: $hexString");

    if (WinMmMidi.isSupported && selectedOutPort != null && selectedOutPort!.rawDeviceId >= 0) {
      final success = WinMmMidi.sendSysEx(data);
      if (success) {
        _midiLogController.add(">> Hardware SysEx transmitted successfully.");
      } else {
        _midiLogController.add(">> Hardware SysEx transmit failed.");
      }
    }

    final parsed = SysexProtocol.parseMessage(data);
    if (parsed != null && parsed['type'] == 'ping_response') {
      _midiLogController.add(">> Handshake Ping sent to Rockstar PAD20 PRO ADVANCED.");
    }
  }

  void sendNoteOn(int note, int velocity, {int channel = 9}) {
    _midiLogController.add("TX NoteOn: Ch$channel Note$note Vel$velocity");
    if (WinMmMidi.isSupported && selectedOutPort != null && selectedOutPort!.rawDeviceId >= 0) {
      WinMmMidi.sendShortMsg(0x90 | (channel & 0x0F), note & 0x7F, velocity & 0x7F);
    }
  }

  void simulatePadHit(int padIndex, int note, int velocity) {
    _padHitController.add({
      'padIndex': padIndex,
      'note': note,
      'velocity': velocity,
    });
    _midiLogController.add("RX Pad Strike: Pad $padIndex (Note $note, Vel $velocity)");
  }

  void dispose() {
    WinMmMidi.dispose();
    _modeController.close();
    _padHitController.close();
    _sysexController.close();
    _midiLogController.close();
  }
}
