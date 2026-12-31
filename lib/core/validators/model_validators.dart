// Centralized validation engine mirroring exact legacy error strings from PAD20 PRO ADVANCED MUSIC ASSISTANT.exe

class ValidationResult {
  final bool isValid;
  final String? errorMessage;

  const ValidationResult.success()
      : isValid = true,
        errorMessage = null;

  const ValidationResult.failure(this.errorMessage) : isValid = false;

  @override
  String toString() => isValid ? "Valid" : "Invalid: $errorMessage";
}

class ModelValidators {
  // Exact hardware memory ceilings
  static const int maxPatternNotes = 299; // "The total number of notes in one pattern must be less than 300"
  static const int maxSongSteps = 128;   // "The number of pattern must be less than or equal to 128"
  static const int maxMidiNote = 127;    // "MIDI NOTE should be [0,127]"
  static const int minMidiNote = 0;
  static const int maxVolume = 32;       // "The volume must be 0 <= vol <= 32"
  static const int minVolume = 0;
  static const int minPan = -8;          // "The Pan must be -8"
  static const int maxPan = 8;
  static const int minPitch = -12;       // "The Pitch must be -12" (full octave)
  static const int maxPitch = 12;
  static const int minVoiceId = 1;       // "The Voice ID must be 1"
  static const int maxVoiceId = 1057;

  /// Validates kit, pattern, song, or configure name
  /// Rule: "The [entity] name must be combination of letters,digits and 5 special characters"
  static ValidationResult validateName(String name, {required String entityType, int maxLength = 12}) {
    if (name.trim().isEmpty) {
      return ValidationResult.failure("The $entityType name must not be null");
    }
    if (name.length > maxLength) {
      return ValidationResult.failure("The $entityType name must be at most $maxLength characters");
    }
    // Letters, digits, and 5 special characters (space, dash, underscore, dot, exclamation)
    final validRegex = RegExp(r"^[a-zA-Z0-9 \-_!.]+$");
    if (!validRegex.hasMatch(name)) {
      return ValidationResult.failure(
        "The $entityType name must be combination of letters,digits and 5 special characters",
      );
    }
    return const ValidationResult.success();
  }

  /// Validates Master Kit Volume: 0..32
  static ValidationResult validateKitVolume(int vol) {
    if (vol < minVolume || vol > maxVolume) {
      return const ValidationResult.failure("The kit volume must be between 0 and 32");
    }
    return const ValidationResult.success();
  }

  /// Validates Pad Pitch: -12..+12 semitones
  static ValidationResult validatePitch(int pitch) {
    if (pitch < minPitch || pitch > maxPitch) {
      return const ValidationResult.failure("The Pitch must be between -12 and +12");
    }
    return const ValidationResult.success();
  }

  /// Validates Pad Parameters
  static ValidationResult validatePadParams({
    required int voiceId,
    required int volume,
    required int pan,
    required int fxLevel,
    required int pitch,
    int curve = 0,
    int decay = 0,
    int exclusive = 0,
  }) {
    if (voiceId < minVoiceId || voiceId > maxVoiceId) {
      return const ValidationResult.failure("The Voice ID must be between $minVoiceId and $maxVoiceId");
    }
    if (volume < minVolume || volume > maxVolume) {
      return const ValidationResult.failure("The volume must be between 0 and 32");
    }
    if (pan < minPan || pan > maxPan) {
      return const ValidationResult.failure("The Pan must be between -8 and +8");
    }
    if (fxLevel < 0 || fxLevel > 32) {
      return const ValidationResult.failure("The FX level must be between 0 and 32");
    }
    if (pitch < minPitch || pitch > maxPitch) {
      return const ValidationResult.failure("The Pitch must be between -12 and +12");
    }
    if (curve < 0 || curve > 9) {
      return const ValidationResult.failure("The Curve must be between 0 and 9");
    }
    if (decay < -5 || decay > 32) {
      return const ValidationResult.failure("The Decay must be within valid range");
    }
    if (exclusive < 0 || exclusive > 2) {
      return const ValidationResult.failure("The Exclusive must be 0 (OFF), 1 (Group1), or 2 (Group2)");
    }
    return const ValidationResult.success();
  }

  /// Validates Note Mapping
  static ValidationResult validateMidiNote(int note) {
    if (note < minMidiNote || note > maxMidiNote) {
      return const ValidationResult.failure("MIDI NOTE should be [0,127]");
    }
    return const ValidationResult.success();
  }

  /// Validates Pattern Total Note Count across all segments
  static ValidationResult validatePatternNoteCount(int totalNotes) {
    if (totalNotes >= maxPatternNotes) {
      return const ValidationResult.failure("The total number of notes in one pattern must be less than 300");
    }
    return const ValidationResult.success();
  }

  /// Validates Song Step Count
  static ValidationResult validateSongStepCount(int stepCount) {
    if (stepCount >= maxSongSteps) {
      return const ValidationResult.failure("The number of pattern must be less than or equal to 128");
    }
    return const ValidationResult.success();
  }

  /// Validates Fill Insert Time
  static ValidationResult validateFillInsertTime(int beat, int tick, {required bool isSegmentA}) {
    if (beat < 1 || beat > 127) {
      return const ValidationResult.failure("The fill insert time must be less than or equal to 127 beat");
    }
    if (isSegmentA && (beat < 1 || (beat == 1 && tick == 0))) {
      return const ValidationResult.failure("The fill insert time must be more than 001:000 when step is A");
    }
    return const ValidationResult.success();
  }

  /// Validates destination target slot for safety:
  /// - Kits: User slots 51..100 only (Slots 1..50 are Factory ROM presets)
  /// - Patterns: User slots 51..100 only (Slots 1..50 are Factory presets)
  /// - Songs: User slots 1..100
  /// - Maps: Config slots 1..999
  static ValidationResult validateTargetSlot(int slot, int fileType) {
    switch (fileType) {
      case 1: // Kit
        if (slot < 51 || slot > 100) {
          return ValidationResult.failure(
            "Hardware Safety Interlock: Slot $slot is a Factory Protected ROM Kit (1-50). Only User Kits (Kit051.kit - Kit100.kit) can be downloaded.",
          );
        }
        break;
      case 2: // Pattern
        if (slot < 51 || slot > 100) {
          return ValidationResult.failure(
            "Hardware Safety Interlock: Pattern $slot is a Factory Preset Pattern (1-50). Only User Patterns (Ptn051.ptn - Ptn100.ptn) can be downloaded.",
          );
        }
        break;
      case 3: // Song
        if (slot < 1 || slot > 100) {
          return const ValidationResult.failure("Song slot must be between 001 and 100");
        }
        break;
      case 4: // Map
        if (slot < 1 || slot > 999) {
          return const ValidationResult.failure("Config slot must be between 001 and 999");
        }
        break;
    }
    return const ValidationResult.success();
  }

  /// Validates File Name formats:
  /// Kit051.kit .. Kit100.kit
  /// Ptn051.ptn .. Ptn100.ptn
  /// Song001.song .. Song100.song
  /// Config001.map .. Config100.map
  static ValidationResult validateFileName(String fileName, int fileType) {
    switch (fileType) {
      case 1: // Kit
        final match = RegExp(r"^Kit(\d{3})\.kit$", caseSensitive: false).firstMatch(fileName);
        if (match == null) {
          return const ValidationResult.failure("The correct format of kit file name is: Kitxxx.kit");
        }
        final slot = int.tryParse(match.group(1)!) ?? 0;
        if (slot < 51 || slot > 100) {
          return ValidationResult.failure(
            "Hardware Safety Interlock: Slot $slot is a Factory Protected ROM Kit (1-50). Only User Kits (Kit051.kit - Kit100.kit) can be downloaded.",
          );
        }
        break;

      case 2: // Pattern
        final match = RegExp(r"^Ptn(\d{3})\.ptn$", caseSensitive: false).firstMatch(fileName);
        if (match == null) {
          return const ValidationResult.failure("The correct format of pattern file name is: Ptnxxx.ptn");
        }
        final slot = int.tryParse(match.group(1)!) ?? 0;
        if (slot < 51 || slot > 100) {
          return ValidationResult.failure(
            "Hardware Safety Interlock: Pattern $slot is a Factory Preset Pattern (1-50). Only User Patterns (Ptn051.ptn - Ptn100.ptn) can be downloaded.",
          );
        }
        break;

      case 3: // Song
        final match = RegExp(r"^Song(\d{3})\.song$", caseSensitive: false).firstMatch(fileName);
        if (match == null) {
          return const ValidationResult.failure("The correct format of song file name is: Songxxx.song");
        }
        final slot = int.tryParse(match.group(1)!) ?? 0;
        if (slot < 1 || slot > 100) {
          return const ValidationResult.failure("Song slot must be between 001 and 100");
        }
        break;

      case 4: // Map
        final match = RegExp(r"^Config(\d{3})\.map$", caseSensitive: false).firstMatch(fileName);
        if (match == null) {
          return const ValidationResult.failure("The correct format of configure file name is: Configxxx.map");
        }
        break;

      default:
        return const ValidationResult.failure("Invalid file type");
    }
    return const ValidationResult.success();
  }
}
