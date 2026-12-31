class HardwareConstants {
  // 1. DRUM KIT (Menu 1): Master DSP FX Algorithms
  static const List<String> fxTypeNames = [
    "Room 1",
    "Room 2",
    "Hall 1",
    "Hall 2",
    "Plate",
    "Delay",
    "Pan Delay",
    "Chorus",
  ];

  // 2. INSTRUMENTS (Menu 2): 30 Hardware Velocity Curves & Multi-Layer Windows
  static const List<String> velocityCurveNames = [
    "Linear (Standard)",
    "Hard 1 (Strong strike)",
    "Hard 2 (Heavy punch)",
    "Soft 1 (High response)",
    "Soft 2 (Extra gentle)",
    "V1-42 (Layer 1 Soft)",
    "V43-80 (Layer 2 Medium)",
    "V81-127 (Layer 3 Hard)",
    "V1-80 (2-Layer Split Low)",
    "V81-127 (2-Layer Split High)",
    "V1-49 (Window Low 1)",
    "V50-127 (Window High 1)",
    "V1-60 (Window Low 2)",
    "V61-127 (Window High 2)",
    "V1-75 (Window Low 3)",
    "V76-127 (Window High 3)",
    "V1-85 (Window Low 4)",
    "V86-127 (Window High 4)",
    "V1-95 (Window Low 5)",
    "V96-127 (Window High 5)",
    "V1-100 (Window Low 6)",
    "V101-127 (Window High 6)",
    "V1-105 (Window Low 7)",
    "V106-127 (Window High 7)",
    "V1-120 (Window Low 8)",
    "V121-127 (Accent Hit)",
    "V43-80 (Mid Range)",
    "V50-85 (Mid High)",
    "V61-95 (Upper Mid)",
    "V76-105 (High Mid)",
  ];

  // 2. INSTRUMENTS (Menu 2): Repeat Subdivisions
  static const List<String> repeatSubdivisions = [
    "OFF",
    "1/2",
    "1/3",
    "1/4",
    "1/6",
    "1/8",
  ];

  // 2. INSTRUMENTS (Menu 2): Repeat Times
  static const List<String> repeatTimesOptions = [
    "OFF",
    "2 Hits",
    "3 Hits",
    "4 Hits",
    "5 Hits",
    "6 Hits",
    "7 Hits",
    "8 Hits",
  ];

  // 2. INSTRUMENTS (Menu 2): Exclusive Choke Groups
  static const List<String> exclusiveGroupNames = [
    "OFF (Poly)",
    "GRP 1 (Hi-Hat Mute)",
    "GRP 2 (Percussion Choke)",
  ];

  // 3. TRIGGERS (Menu 3): Trigger Sensor Dynamic Curves
  static const List<String> triggerCurveNames = [
    "Normal (Standard Linear)",
    "Exp 1 (Dynamic Strike 1)",
    "Exp 2 (Dynamic Strike 2)",
    "Log 1 (Soft Strike 1)",
    "Log 2 (Soft Strike 2)",
    "Finger (Hand / Finger Tap)",
    "Loud (Punchy / Stable)",
  ];

  // 3. TRIGGERS (Menu 3): Foot Pedal 11 Functions
  static const List<String> pedal11Modes = [
    "Trigger (Kick / Pad)",
    "Play / Stop Control",
    "Fill Control",
  ];

  // 3. TRIGGERS (Menu 3): Foot Pedal 12 Functions
  static const List<String> pedal12Modes = [
    "Hi-Hat Pedal (Continuous)",
    "Play / Stop Control",
    "Fill Control",
  ];

  // 4. METRONOME (Menu 4): Click Modes
  static const List<String> metroClickModes = [
    "OFF",
    "ON",
    "RECORD",
    "PLYBAK",
  ];

  // 4. METRONOME (Menu 4): Click Subdivision Intervals
  static const List<String> metroIntervalNames = [
    "1/4 Note",
    "1/8 Note",
    "1/12 Note",
    "1/16 Note",
    "1/24 Note",
  ];

  // 6. UTILITY (Menu 6): Auto Shutdown Durations
  static const List<String> autoShutdownDurations = [
    "30 Minutes",
    "60 Minutes",
    "Disabled (Always On)",
  ];

  // 7. RECORD SETUP (Menu 7): Quantize Grid Resolutions
  static const List<String> quantizeResolutionNames = [
    "Off (1/768 PPQN)",
    "1/4 Note",
    "1/6 Note",
    "1/8 Note",
    "1/12 Note",
    "1/16 Note",
    "1/24 Note",
    "1/32 Note",
    "1/48 Note",
    "1/64 Note",
  ];

  // Kit Link Modes
  static const List<String> kitLinkModes = [
    "Link: Pattern Auto-Sync",
    "Manual: Fixed",
  ];
}

