class OcrConfig {
  const OcrConfig._();

  static const double clusterDistanceRatio = 0.15;
  static const double minConfidence = 0.4;

  static const int liveSessionCount = 5;
  static const Duration liveSessionInterval = Duration(milliseconds: 300);

  static const int stillSessionCount = 4;
}
