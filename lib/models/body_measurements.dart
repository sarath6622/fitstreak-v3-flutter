import 'package:cloud_firestore/cloud_firestore.dart';

class BodyMeasurements {
  final String id;
  final String userId;
  final DateTime date;
  final double? chest; // cm
  final double? waist; // cm
  final double? hips; // cm
  final double? arms; // cm
  final double? thighs; // cm
  final double? weight; // kg
  final double? bodyFat; // percentage
  final String? notes;

  BodyMeasurements({
    required this.id,
    required this.userId,
    required this.date,
    this.chest,
    this.waist,
    this.hips,
    this.arms,
    this.thighs,
    this.weight,
    this.bodyFat,
    this.notes,
  });

  factory BodyMeasurements.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BodyMeasurements(
      id: doc.id,
      userId: data['userId'] as String,
      date: (data['date'] as Timestamp).toDate(),
      chest: data['chest']?.toDouble(),
      waist: data['waist']?.toDouble(),
      hips: data['hips']?.toDouble(),
      arms: data['arms']?.toDouble(),
      thighs: data['thighs']?.toDouble(),
      weight: data['weight']?.toDouble(),
      bodyFat: data['bodyFat']?.toDouble(),
      notes: data['notes'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'date': Timestamp.fromDate(date),
      'chest': chest,
      'waist': waist,
      'hips': hips,
      'arms': arms,
      'thighs': thighs,
      'weight': weight,
      'bodyFat': bodyFat,
      'notes': notes,
    };
  }

  BodyMeasurements copyWith({
    String? id,
    String? userId,
    DateTime? date,
    double? chest,
    double? waist,
    double? hips,
    double? arms,
    double? thighs,
    double? weight,
    double? bodyFat,
    String? notes,
  }) {
    return BodyMeasurements(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      chest: chest ?? this.chest,
      waist: waist ?? this.waist,
      hips: hips ?? this.hips,
      arms: arms ?? this.arms,
      thighs: thighs ?? this.thighs,
      weight: weight ?? this.weight,
      bodyFat: bodyFat ?? this.bodyFat,
      notes: notes ?? this.notes,
    );
  }
}
