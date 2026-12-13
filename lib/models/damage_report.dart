class DamageReport {
  final String id;
  final String imagePath;
  final double latitude;
  final double longitude;
  final String damageType;
  final double confidence; // 0.0 - 1.0
  final String severity; // Low, Medium, High
  final String status; // Pending, In Progress, Fixed
  final DateTime createdAt;

  const DamageReport({
    required this.id,
    required this.imagePath,
    required this.latitude,
    required this.longitude,
    required this.damageType,
    required this.confidence,
    required this.severity,
    this.status = 'Pending',
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'imagePath': imagePath,
        'latitude': latitude,
        'longitude': longitude,
        'damageType': damageType,
        'confidence': confidence,
        'severity': severity,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
      };

  factory DamageReport.fromJson(Map<String, dynamic> json) {
    return DamageReport(
      id: json['id'] as String,
      imagePath: json['imagePath'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      damageType: json['damageType'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      severity: json['severity'] as String,
      status: (json['status'] as String?) ?? 'Pending',
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}