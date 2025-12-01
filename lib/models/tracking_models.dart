import 'package:cloud_firestore/cloud_firestore.dart';

class SetData {
  final int setNumber;
  final double weight;
  final int reps;
  final bool isPR;
  final bool isCompleted;
  final String? notes;
  final DateTime timestamp;

  SetData({
    required this.setNumber,
    required this.weight,
    required this.reps,
    this.isPR = false,
    this.isCompleted = true,
    this.notes,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() => {
    'setNumber': setNumber,
    'weight': weight,
    'reps': reps,
    'isPR': isPR,
    'isCompleted': isCompleted,
    'notes': notes,
    'timestamp': Timestamp.fromDate(timestamp),
  };

  factory SetData.fromJson(Map<String, dynamic> json) {
    return SetData(
      setNumber: json['setNumber'] as int,
      weight: (json['weight'] as num).toDouble(),
      reps: json['reps'] as int,
      isPR: json['isPR'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? true,
      notes: json['notes'] as String?,
      timestamp: (json['timestamp'] as Timestamp).toDate(),
    );
  }
}

class WorkoutHistory {
  final DateTime date;
  final List<SetData> sets;
  final double totalVolume;
  final bool hasPR;

  WorkoutHistory({
    required this.date,
    required this.sets,
    required this.totalVolume,
    required this.hasPR,
  });
}

class AISuggestion {
  final double weight;
  final String reps;
  final String reasoning;

  AISuggestion({
    required this.weight,
    required this.reps,
    required this.reasoning,
  });
}
