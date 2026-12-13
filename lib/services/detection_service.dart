import 'dart:math';

class DetectionResult {
  final String damageType;
  final double confidence; // 0.0 - 1.0
  final String severity; // Low, Medium, High

  /// true while the result is fake test data (before YOLO is connected).
  final bool isDemo;

  const DetectionResult({
    required this.damageType,
    required this.confidence,
    required this.severity,
    this.isDemo = false,
  });
}

class DetectionService {
  /// Analyses a photo and returns the damage found.
  ///
  /// TODO (Step B): replace the body of this method with real YOLO
  /// detection (backend API call or on-device TFLite). Keep the same
  /// return type so no other file needs to change.
  static Future<DetectionResult> analyze(String imagePath) async {
    await Future.delayed(const Duration(milliseconds: 900));

    final random = Random();
    const types = [
      'Pothole',
      'Longitudinal Crack',
      'Transverse Crack',
      'Alligator Crack',
    ];
    const severities = ['Low', 'Medium', 'High'];

    return DetectionResult(
      damageType: types[random.nextInt(types.length)],
      confidence: 0.6 + random.nextDouble() * 0.35,
      severity: severities[random.nextInt(severities.length)],
      isDemo: true,
    );
  }
}