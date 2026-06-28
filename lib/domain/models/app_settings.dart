import 'package:camera/camera.dart';

import 'package:number_detectors/domain/models/custom_number_format.dart';

class AppSettings {
  const AppSettings({
    this.recognizeDates = true,
    this.recognizeCurrency = true,
    this.recognizeDecimals = true,
    this.recognizeTime = true,
    this.recognizeSpacedNumbers = true,
    this.customFormats = const [],
    this.displayGrouping = false,
    this.preferDateInterpretation = false,
    this.cameraResolution = ResolutionPreset.high,
    this.ocrInputScale = 1.0,
    this.liveSessionCount = 5,
    this.liveSessionIntervalMs = 300,
    this.stillSessionCount = 4,
    this.minConfidence = 0.4,
    this.clusterDistanceRatio = 0.15,
    this.autoSaveCaptures = true,
    this.maxHistoryItems = 100,
  });

  final bool recognizeDates;
  final bool recognizeCurrency;
  final bool recognizeDecimals;
  final bool recognizeTime;
  final bool recognizeSpacedNumbers;
  final List<CustomNumberFormat> customFormats;
  final bool displayGrouping;
  final bool preferDateInterpretation;
  final ResolutionPreset cameraResolution;
  final double ocrInputScale;
  final int liveSessionCount;
  final int liveSessionIntervalMs;
  final int stillSessionCount;
  final double minConfidence;
  final double clusterDistanceRatio;
  final bool autoSaveCaptures;
  final int maxHistoryItems;

  bool hasSameOcrSettingsAs(AppSettings other) {
    return cameraResolution == other.cameraResolution &&
        ocrInputScale == other.ocrInputScale &&
        liveSessionCount == other.liveSessionCount &&
        liveSessionIntervalMs == other.liveSessionIntervalMs &&
        stillSessionCount == other.stillSessionCount &&
        minConfidence == other.minConfidence &&
        clusterDistanceRatio == other.clusterDistanceRatio;
  }

  AppSettings copyWith({
    bool? recognizeDates,
    bool? recognizeCurrency,
    bool? recognizeDecimals,
    bool? recognizeTime,
    bool? recognizeSpacedNumbers,
    List<CustomNumberFormat>? customFormats,
    bool? displayGrouping,
    bool? preferDateInterpretation,
    ResolutionPreset? cameraResolution,
    double? ocrInputScale,
    int? liveSessionCount,
    int? liveSessionIntervalMs,
    int? stillSessionCount,
    double? minConfidence,
    double? clusterDistanceRatio,
    bool? autoSaveCaptures,
    int? maxHistoryItems,
  }) {
    return AppSettings(
      recognizeDates: recognizeDates ?? this.recognizeDates,
      recognizeCurrency: recognizeCurrency ?? this.recognizeCurrency,
      recognizeDecimals: recognizeDecimals ?? this.recognizeDecimals,
      recognizeTime: recognizeTime ?? this.recognizeTime,
      recognizeSpacedNumbers:
          recognizeSpacedNumbers ?? this.recognizeSpacedNumbers,
      customFormats: customFormats ?? this.customFormats,
      displayGrouping: displayGrouping ?? this.displayGrouping,
      preferDateInterpretation:
          preferDateInterpretation ?? this.preferDateInterpretation,
      cameraResolution: cameraResolution ?? this.cameraResolution,
      ocrInputScale: ocrInputScale ?? this.ocrInputScale,
      liveSessionCount: liveSessionCount ?? this.liveSessionCount,
      liveSessionIntervalMs:
          liveSessionIntervalMs ?? this.liveSessionIntervalMs,
      stillSessionCount: stillSessionCount ?? this.stillSessionCount,
      minConfidence: minConfidence ?? this.minConfidence,
      clusterDistanceRatio:
          clusterDistanceRatio ?? this.clusterDistanceRatio,
      autoSaveCaptures: autoSaveCaptures ?? this.autoSaveCaptures,
      maxHistoryItems: maxHistoryItems ?? this.maxHistoryItems,
    );
  }

  AppSettings mergeOcrSettingsFrom(AppSettings draft) {
    return copyWith(
      cameraResolution: draft.cameraResolution,
      ocrInputScale: draft.ocrInputScale,
      liveSessionCount: draft.liveSessionCount,
      liveSessionIntervalMs: draft.liveSessionIntervalMs,
      stillSessionCount: draft.stillSessionCount,
      minConfidence: draft.minConfidence,
      clusterDistanceRatio: draft.clusterDistanceRatio,
    );
  }

  Map<String, dynamic> toJson() => {
        'recognizeDates': recognizeDates,
        'recognizeCurrency': recognizeCurrency,
        'recognizeDecimals': recognizeDecimals,
        'recognizeTime': recognizeTime,
        'recognizeSpacedNumbers': recognizeSpacedNumbers,
        'customFormats': customFormats.map((format) => format.toJson()).toList(),
        'displayGrouping': displayGrouping,
        'preferDateInterpretation': preferDateInterpretation,
        'cameraResolution': cameraResolution.name,
        'ocrInputScale': ocrInputScale,
        'liveSessionCount': liveSessionCount,
        'liveSessionIntervalMs': liveSessionIntervalMs,
        'stillSessionCount': stillSessionCount,
        'minConfidence': minConfidence,
        'clusterDistanceRatio': clusterDistanceRatio,
        'autoSaveCaptures': autoSaveCaptures,
        'maxHistoryItems': maxHistoryItems,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    final customFormats = _readCustomFormats(json);

    return AppSettings(
      recognizeDates: json['recognizeDates'] as bool? ?? true,
      recognizeCurrency: json['recognizeCurrency'] as bool? ?? true,
      recognizeDecimals: json['recognizeDecimals'] as bool? ?? true,
      recognizeTime: json['recognizeTime'] as bool? ?? true,
      recognizeSpacedNumbers:
          json['recognizeSpacedNumbers'] as bool? ?? true,
      customFormats: customFormats,
      displayGrouping: json['displayGrouping'] as bool? ?? false,
      preferDateInterpretation:
          json['preferDateInterpretation'] as bool? ?? false,
      cameraResolution: _resolutionFromName(
        json['cameraResolution'] as String? ?? 'high',
      ),
      ocrInputScale: (json['ocrInputScale'] as num?)?.toDouble() ?? 1.0,
      liveSessionCount: json['liveSessionCount'] as int? ?? 5,
      liveSessionIntervalMs: json['liveSessionIntervalMs'] as int? ?? 300,
      stillSessionCount: json['stillSessionCount'] as int? ?? 4,
      minConfidence: (json['minConfidence'] as num?)?.toDouble() ?? 0.4,
      clusterDistanceRatio:
          (json['clusterDistanceRatio'] as num?)?.toDouble() ?? 0.15,
      autoSaveCaptures: json['autoSaveCaptures'] as bool? ?? true,
      maxHistoryItems: json['maxHistoryItems'] as int? ?? 100,
    );
  }

  static List<CustomNumberFormat> _readCustomFormats(
    Map<String, dynamic> json,
  ) {
    final raw = json['customFormats'];
    if (raw is List) {
      return raw
          .whereType<Map<String, dynamic>>()
          .map(CustomNumberFormat.fromJson)
          .toList();
    }

    final legacyPattern = json['customNumberPattern'] as String? ?? '';
    final legacyEnabled = json['useCustomNumberPattern'] as bool? ?? false;
    if (legacyPattern.trim().isNotEmpty) {
      return [
        CustomNumberFormat(
          id: 'legacy',
          example: legacyPattern,
          pattern: legacyPattern,
          enabled: legacyEnabled,
        ),
      ];
    }

    return const [];
  }

  static ResolutionPreset _resolutionFromName(String name) {
    return ResolutionPreset.values.firstWhere(
      (preset) => preset.name == name,
      orElse: () => ResolutionPreset.high,
    );
  }
}
