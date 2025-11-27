import 'package:cloud_firestore/cloud_firestore.dart';

class ExerciseModel {
  final String id;
  final String name;
  final String category;
  final String? description;
  final List<String>? muscleGroups;
  final String? equipment;

  ExerciseModel({
    required this.id,
    required this.name,
    required this.category,
    this.description,
    this.muscleGroups,
    this.equipment,
  });

  factory ExerciseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ExerciseModel(
      id: doc.id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      description: data['description'],
      muscleGroups: (data['muscleGroups'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      equipment: data['equipment'],
    );
  }

  factory ExerciseModel.fromMap(Map<String, dynamic> data, String id) {
    return ExerciseModel(
      id: id,
      name: data['name'] ?? '',
      category: data['category'] ?? '',
      description: data['description'],
      muscleGroups: (data['muscleGroups'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList(),
      equipment: data['equipment'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'category': category,
      'description': description,
      'muscleGroups': muscleGroups,
      'equipment': equipment,
    };
  }
}
