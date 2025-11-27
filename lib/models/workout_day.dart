import 'package:cloud_firestore/cloud_firestore.dart';
import 'workout_plan.dart';

class WorkoutDay {
  final String date; // YYYY-MM-DD format
  final List<WorkoutPlan> plans;
  final DateTime? completedAt;
  final bool isRestDay;

  WorkoutDay({
    required this.date,
    required this.plans,
    this.completedAt,
    this.isRestDay = false,
  });

  factory WorkoutDay.fromFirestore(String date, Map<String, dynamic> data) {
    return WorkoutDay(
      date: date,
      plans: (data['plans'] as List<dynamic>?)
              ?.map((e) => WorkoutPlan.fromFirestore(e as Map<String, dynamic>))
              .toList() ??
          [],
      completedAt: (data['completedAt'] as Timestamp?)?.toDate(),
      isRestDay: data['isRestDay'] ?? false,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'plans': plans.map((p) => p.toFirestore()).toList(),
      'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
      'isRestDay': isRestDay,
    };
  }

  bool get hasWorkouts => plans.isNotEmpty;

  bool get isCompleted => completedAt != null;
}
