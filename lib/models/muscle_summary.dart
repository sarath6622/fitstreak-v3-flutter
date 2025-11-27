class MuscleSummary {
  final String muscleGroup;
  final String lastTrained;
  final int daysAgo;
  final String intensity;
  final double totalVolume;

  MuscleSummary({
    required this.muscleGroup,
    required this.lastTrained,
    required this.daysAgo,
    required this.intensity,
    this.totalVolume = 0.0,
  });

  factory MuscleSummary.fromJson(Map<String, dynamic> json) {
    return MuscleSummary(
      muscleGroup: json['muscleGroup'] as String,
      lastTrained: json['lastTrained'] as String,
      daysAgo: json['daysAgo'] as int,
      intensity: json['intensity'] as String,
      totalVolume: (json['totalVolume'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
