import 'dart:convert';
import 'package:equatable/equatable.dart';

class BackupMetadata extends Equatable {
  final String title;
  final String description;
  final String createdAt;
  final String hardwareModel;
  final String deviceUsbVidPid;
  final String appVersion;
  final int totalFiles;
  final int kitCount;
  final int patternCount;
  final int songCount;
  final int mapCount;
  final List<Map<String, dynamic>> files;

  const BackupMetadata({
    required this.title,
    required this.description,
    required this.createdAt,
    this.hardwareModel = 'Rockstar PAD20 PRO ADVANCED',
    this.deviceUsbVidPid = 'VID_0A67&PID_8E00',
    this.appVersion = '2.0.0',
    required this.totalFiles,
    required this.kitCount,
    required this.patternCount,
    required this.songCount,
    required this.mapCount,
    required this.files,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'createdAt': createdAt,
        'hardwareModel': hardwareModel,
        'deviceUsbVidPid': deviceUsbVidPid,
        'appVersion': appVersion,
        'firmwareRomProtection': 'Active (Factory ROM 001-050 read-only, User Flash 051-100 backed up)',
        'summary': {
          'totalFiles': totalFiles,
          'kitCount': kitCount,
          'patternCount': patternCount,
          'songCount': songCount,
          'mapCount': mapCount,
        },
        'files': files,
      };

  factory BackupMetadata.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] as Map<String, dynamic>?;
    return BackupMetadata(
      title: json['title'] as String? ?? 'Untitled Backup',
      description: json['description'] as String? ?? '',
      createdAt: json['createdAt'] as String? ?? '',
      hardwareModel: json['hardwareModel'] as String? ?? 'Rockstar PAD20 PRO ADVANCED',
      deviceUsbVidPid: json['deviceUsbVidPid'] as String? ?? 'VID_0A67&PID_8E00',
      appVersion: json['appVersion'] as String? ?? '2.0.0',
      totalFiles: summary?['totalFiles'] as int? ?? json['totalFiles'] as int? ?? 0,
      kitCount: summary?['kitCount'] as int? ?? json['kitCount'] as int? ?? 0,
      patternCount: summary?['patternCount'] as int? ?? json['patternCount'] as int? ?? 0,
      songCount: summary?['songCount'] as int? ?? json['songCount'] as int? ?? 0,
      mapCount: summary?['mapCount'] as int? ?? json['mapCount'] as int? ?? 0,
      files: (json['files'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
    );
  }

  String toPrettyJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  @override
  List<Object?> get props => [
        title,
        description,
        createdAt,
        hardwareModel,
        deviceUsbVidPid,
        appVersion,
        totalFiles,
        kitCount,
        patternCount,
        songCount,
        mapCount,
        files,
      ];
}

