import 'dart:ffi';
import 'dart:io';
import 'dart:typed_data';
import 'package:ffi/ffi.dart';

// --- WinMM Structures ---

final class MidiInCapsW extends Struct {
  @Uint16()
  external int wMid;
  @Uint16()
  external int wPid;
  @Uint32()
  external int vDriverVersion;
  @Array(32)
  external Array<Uint16> szPname;
  @Uint32()
  external int dwSupport;
}

final class MidiOutCapsW extends Struct {
  @Uint16()
  external int wMid;
  @Uint16()
  external int wPid;
  @Uint32()
  external int vDriverVersion;
  @Array(32)
  external Array<Uint16> szPname;
  @Uint16()
  external int wTechnology;
  @Uint16()
  external int wVoices;
  @Uint16()
  external int wNotes;
  @Uint16()
  external int wChannelMask;
  @Uint32()
  external int dwSupport;
}

final class MidiHdr extends Struct {
  external Pointer<Uint8> lpData;
  @Uint32()
  external int dwBufferLength;
  @Uint32()
  external int dwBytesRecorded;
  @IntPtr()
  external int dwUser;
  @Uint32()
  external int dwFlags;
  external Pointer<MidiHdr> lpNext;
  @IntPtr()
  external int reserved;
  @Uint32()
  external int dwOffset;
}

// --- Function Signatures ---
typedef MidiInGetNumDevsC = Uint32 Function();
typedef MidiInGetNumDevsDart = int Function();

typedef MidiInGetDevCapsWC = Uint32 Function(
    IntPtr uDeviceID, Pointer<MidiInCapsW> lpCaps, Uint32 cbCaps);
typedef MidiInGetDevCapsWDart = int Function(
    int uDeviceID, Pointer<MidiInCapsW> lpCaps, int cbCaps);

typedef MidiOutGetNumDevsC = Uint32 Function();
typedef MidiOutGetNumDevsDart = int Function();

typedef MidiOutGetDevCapsWC = Uint32 Function(
    IntPtr uDeviceID, Pointer<MidiOutCapsW> lpCaps, Uint32 cbCaps);
typedef MidiOutGetDevCapsWDart = int Function(
    int uDeviceID, Pointer<MidiOutCapsW> lpCaps, int cbCaps);

typedef MidiOutOpenC = Uint32 Function(Pointer<IntPtr> lphmo, Uint32 uDeviceID,
    IntPtr dwCallback, IntPtr dwInstance, Uint32 fdwOpen);
typedef MidiOutOpenDart = int Function(Pointer<IntPtr> lphmo, int uDeviceID,
    int dwCallback, int dwInstance, int fdwOpen);

typedef MidiOutCloseC = Uint32 Function(IntPtr hmo);
typedef MidiOutCloseDart = int Function(int hmo);

typedef MidiOutShortMsgC = Uint32 Function(IntPtr hmo, Uint32 dwMsg);
typedef MidiOutShortMsgDart = int Function(int hmo, int dwMsg);

typedef MidiOutLongMsgC = Uint32 Function(
    IntPtr hmo, Pointer<MidiHdr> lpMidiOutHdr, Uint32 cbMidiOutHdr);
typedef MidiOutLongMsgDart = int Function(
    int hmo, Pointer<MidiHdr> lpMidiOutHdr, int cbMidiOutHdr);

typedef MidiOutPrepareHeaderC = Uint32 Function(
    IntPtr hmo, Pointer<MidiHdr> lpMidiOutHdr, Uint32 cbMidiOutHdr);
typedef MidiOutPrepareHeaderDart = int Function(
    int hmo, Pointer<MidiHdr> lpMidiOutHdr, int cbMidiOutHdr);

typedef MidiOutUnprepareHeaderC = Uint32 Function(
    IntPtr hmo, Pointer<MidiHdr> lpMidiOutHdr, Uint32 cbMidiOutHdr);
typedef MidiOutUnprepareHeaderDart = int Function(
    int hmo, Pointer<MidiHdr> lpMidiOutHdr, int cbMidiOutHdr);

typedef MidiInOpenC = Uint32 Function(
    Pointer<IntPtr> lphmi,
    Uint32 uDeviceID,
    Pointer<NativeFunction<MidiInCallbackC>> dwCallback,
    IntPtr dwInstance,
    Uint32 fdwOpen);
typedef MidiInOpenDart = int Function(
    Pointer<IntPtr> lphmi,
    int uDeviceID,
    Pointer<NativeFunction<MidiInCallbackC>> dwCallback,
    int dwInstance,
    int fdwOpen);

typedef MidiInCloseC = Uint32 Function(IntPtr hmi);
typedef MidiInCloseDart = int Function(int hmi);

typedef MidiInStartC = Uint32 Function(IntPtr hmi);
typedef MidiInStartDart = int Function(int hmi);

typedef MidiInStopC = Uint32 Function(IntPtr hmi);
typedef MidiInStopDart = int Function(int hmi);

typedef MidiInCallbackC = Void Function(IntPtr hmi, Uint32 wMsg,
    IntPtr dwInstance, IntPtr dwParam1, IntPtr dwParam2);

class WinMmMidiPortInfo {
  final int id;
  final String name;
  final bool isInput;

  const WinMmMidiPortInfo(
      {required this.id, required this.name, required this.isInput});
}

class WinMmMidi {
  static DynamicLibrary? _winmm;
  static bool get isSupported => Platform.isWindows;

  static MidiInGetNumDevsDart? _midiInGetNumDevs;
  static MidiInGetDevCapsWDart? _midiInGetDevCapsW;
  static MidiOutGetNumDevsDart? _midiOutGetNumDevs;
  static MidiOutGetDevCapsWDart? _midiOutGetDevCapsW;
  static MidiOutOpenDart? _midiOutOpen;
  static MidiOutCloseDart? _midiOutClose;
  static MidiOutShortMsgDart? _midiOutShortMsg;
  static MidiOutLongMsgDart? _midiOutLongMsg;
  static MidiOutPrepareHeaderDart? _midiOutPrepareHeader;
  static MidiOutUnprepareHeaderDart? _midiOutUnprepareHeader;
  static MidiInOpenDart? _midiInOpen;
  static MidiInCloseDart? _midiInClose;
  static MidiInStartDart? _midiInStart;
  static MidiInStopDart? _midiInStop;

  static int _hMidiOut = 0;
  static int _hMidiIn = 0;

  static void Function(int note, int velocity)? onNoteReceived;
  static void Function(Uint8List sysex)? onSysExReceived;

  static bool init() {
    if (!isSupported) return false;
    try {
      _winmm = DynamicLibrary.open('winmm.dll');

      _midiInGetNumDevs = _winmm!
          .lookupFunction<MidiInGetNumDevsC, MidiInGetNumDevsDart>(
              'midiInGetNumDevs');
      _midiInGetDevCapsW = _winmm!
          .lookupFunction<MidiInGetDevCapsWC, MidiInGetDevCapsWDart>(
              'midiInGetDevCapsW');
      _midiOutGetNumDevs = _winmm!
          .lookupFunction<MidiOutGetNumDevsC, MidiOutGetNumDevsDart>(
              'midiOutGetNumDevs');
      _midiOutGetDevCapsW = _winmm!
          .lookupFunction<MidiOutGetDevCapsWC, MidiOutGetDevCapsWDart>(
              'midiOutGetDevCapsW');
      _midiOutOpen =
          _winmm!.lookupFunction<MidiOutOpenC, MidiOutOpenDart>('midiOutOpen');
      _midiOutClose = _winmm!
          .lookupFunction<MidiOutCloseC, MidiOutCloseDart>('midiOutClose');
      _midiOutShortMsg = _winmm!
          .lookupFunction<MidiOutShortMsgC, MidiOutShortMsgDart>(
              'midiOutShortMsg');
      _midiOutLongMsg = _winmm!
          .lookupFunction<MidiOutLongMsgC, MidiOutLongMsgDart>(
              'midiOutLongMsg');
      _midiOutPrepareHeader = _winmm!
          .lookupFunction<MidiOutPrepareHeaderC, MidiOutPrepareHeaderDart>(
              'midiOutPrepareHeader');
      _midiOutUnprepareHeader = _winmm!
          .lookupFunction<MidiOutUnprepareHeaderC, MidiOutUnprepareHeaderDart>(
              'midiOutUnprepareHeader');
      _midiInOpen =
          _winmm!.lookupFunction<MidiInOpenC, MidiInOpenDart>('midiInOpen');
      _midiInClose =
          _winmm!.lookupFunction<MidiInCloseC, MidiInCloseDart>('midiInClose');
      _midiInStart =
          _winmm!.lookupFunction<MidiInStartC, MidiInStartDart>('midiInStart');
      _midiInStop =
          _winmm!.lookupFunction<MidiInStopC, MidiInStopDart>('midiInStop');

      return true;
    } catch (e) {
      return false;
    }
  }

  static List<WinMmMidiPortInfo> getInPorts() {
    if (!isSupported || _midiInGetNumDevs == null) return [];
    final count = _midiInGetNumDevs!();
    final list = <WinMmMidiPortInfo>[];
    final caps = calloc<MidiInCapsW>();

    try {
      for (int i = 0; i < count; i++) {
        final res = _midiInGetDevCapsW!(i, caps, sizeOf<MidiInCapsW>());
        if (res == 0) {
          final nameBuffer = StringBuffer();
          for (int c = 0; c < 32; c++) {
            final code = caps.ref.szPname[c];
            if (code == 0) break;
            nameBuffer.writeCharCode(code);
          }
          list.add(WinMmMidiPortInfo(
              id: i, name: nameBuffer.toString(), isInput: true));
        }
      }
    } finally {
      calloc.free(caps);
    }
    return list;
  }

  static List<WinMmMidiPortInfo> getOutPorts() {
    if (!isSupported || _midiOutGetNumDevs == null) return [];
    final count = _midiOutGetNumDevs!();
    final list = <WinMmMidiPortInfo>[];
    final caps = calloc<MidiOutCapsW>();

    try {
      for (int i = 0; i < count; i++) {
        final res = _midiOutGetDevCapsW!(i, caps, sizeOf<MidiOutCapsW>());
        if (res == 0) {
          final nameBuffer = StringBuffer();
          for (int c = 0; c < 32; c++) {
            final code = caps.ref.szPname[c];
            if (code == 0) break;
            nameBuffer.writeCharCode(code);
          }
          list.add(WinMmMidiPortInfo(
              id: i, name: nameBuffer.toString(), isInput: false));
        }
      }
    } finally {
      calloc.free(caps);
    }
    return list;
  }

  static bool openOutPort(int deviceId) {
    if (!isSupported || _midiOutOpen == null) return false;
    closeOutPort();

    final pHandle = calloc<IntPtr>();
    try {
      final res = _midiOutOpen!(pHandle, deviceId, 0, 0, 0);
      if (res == 0) {
        _hMidiOut = pHandle.value;
        return true;
      }
      return false;
    } finally {
      calloc.free(pHandle);
    }
  }

  static void closeOutPort() {
    if (_hMidiOut != 0 && _midiOutClose != null) {
      _midiOutClose!(_hMidiOut);
      _hMidiOut = 0;
    }
  }

  static bool sendShortMsg(int status, int data1, int data2) {
    if (_hMidiOut == 0 || _midiOutShortMsg == null) return false;
    final msg =
        (status & 0xFF) | ((data1 & 0xFF) << 8) | ((data2 & 0xFF) << 16);
    return _midiOutShortMsg!(_hMidiOut, msg) == 0;
  }

  static bool sendSysEx(Uint8List sysexData) {
    if (_hMidiOut == 0 ||
        _midiOutLongMsg == null ||
        _midiOutPrepareHeader == null) {
      return false;
    }

    final pData = calloc<Uint8>(sysexData.length);
    for (int i = 0; i < sysexData.length; i++) {
      pData[i] = sysexData[i];
    }

    final pHdr = calloc<MidiHdr>();
    pHdr.ref.lpData = pData;
    pHdr.ref.dwBufferLength = sysexData.length;
    pHdr.ref.dwBytesRecorded = sysexData.length;
    pHdr.ref.dwFlags = 0;

    try {
      final prepRes =
          _midiOutPrepareHeader!(_hMidiOut, pHdr, sizeOf<MidiHdr>());
      if (prepRes != 0) return false;

      final sendRes = _midiOutLongMsg!(_hMidiOut, pHdr, sizeOf<MidiHdr>());
      if (sendRes != 0) return false;

      // Unprepare
      _midiOutUnprepareHeader!(_hMidiOut, pHdr, sizeOf<MidiHdr>());
      return true;
    } finally {
      calloc.free(pData);
      calloc.free(pHdr);
    }
  }

  static bool openInPort(int deviceId) {
    if (!isSupported || _midiInOpen == null || _midiInStart == null) {
      return false;
    }
    closeInPort();

    final pHandle = calloc<IntPtr>();
    try {
      final res = _midiInOpen!(pHandle, deviceId, nullptr, 0, 0);
      if (res == 0) {
        _hMidiIn = pHandle.value;
        _midiInStart!(_hMidiIn);
        return true;
      }
      return false;
    } finally {
      calloc.free(pHandle);
    }
  }

  static void closeInPort() {
    if (_hMidiIn != 0 && _midiInClose != null) {
      if (_midiInStop != null) _midiInStop!(_hMidiIn);
      _midiInClose!(_hMidiIn);
      _hMidiIn = 0;
    }
  }

  static void dispose() {
    closeOutPort();
    closeInPort();
  }
}
