import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final DateTime createdAt;
  final DateTime? updatedAt;
  
  // Personal Information
  final DateTime? dateOfBirth;
  final String? gender;
  final double? height; // cm
  final double? weight; // kg
  final double? bodyFat; // percentage
  
  // Fitness Goals
  final String? primaryGoal;
  final double? targetWeight;
  final int? weeklyWorkoutGoal;
  final int? preferredDuration; // minutes
  
  // Preferences
  final List<String>? preferredDays;
  final String? preferredTime;
  final String? equipmentAvailable;
  final String? experienceLevel;
  final List<String>? focusAreas;
  
  // Settings
  final bool notificationsEnabled;
  final String units; // 'metric' or 'imperial'
  final String theme; // 'light', 'dark', 'auto'
  final int defaultRestTime; // seconds

  UserProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    required this.createdAt,
    this.updatedAt,
    this.dateOfBirth,
    this.gender,
    this.height,
    this.weight,
    this.bodyFat,
    this.primaryGoal,
    this.targetWeight,
    this.weeklyWorkoutGoal,
    this.preferredDuration,
    this.preferredDays,
    this.preferredTime,
    this.equipmentAvailable,
    this.experienceLevel,
    this.focusAreas,
    this.notificationsEnabled = true,
    this.units = 'metric',
    this.theme = 'dark',
    this.defaultRestTime = 60,
  });

  int? get age {
    if (dateOfBirth == null) return null;
    final now = DateTime.now();
    int age = now.year - dateOfBirth!.year;
    if (now.month < dateOfBirth!.month ||
        (now.month == dateOfBirth!.month && now.day < dateOfBirth!.day)) {
      age--;
    }
    return age;
  }

  double? get bmi {
    if (height == null || weight == null) return null;
    final heightInMeters = height! / 100;
    return weight! / (heightInMeters * heightInMeters);
  }

  factory UserProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserProfile(
      uid: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      photoUrl: data['photoUrl'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
      dateOfBirth: data['dateOfBirth'] != null
          ? (data['dateOfBirth'] as Timestamp).toDate()
          : null,
      gender: data['gender'],
      height: data['height']?.toDouble(),
      weight: data['weight']?.toDouble(),
      bodyFat: data['bodyFat']?.toDouble(),
      primaryGoal: data['primaryGoal'],
      targetWeight: data['targetWeight']?.toDouble(),
      weeklyWorkoutGoal: data['weeklyWorkoutGoal'],
      preferredDuration: data['preferredDuration'],
      preferredDays: (data['preferredDays'] as List<dynamic>?)?.cast<String>(),
      preferredTime: data['preferredTime'],
      equipmentAvailable: data['equipmentAvailable'],
      experienceLevel: data['experienceLevel'],
      focusAreas: (data['focusAreas'] as List<dynamic>?)?.cast<String>(),
      notificationsEnabled: data['notificationsEnabled'] ?? true,
      units: data['units'] ?? 'metric',
      theme: data['theme'] ?? 'dark',
      defaultRestTime: data['defaultRestTime'] ?? 60,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt ?? DateTime.now()),
      'dateOfBirth': dateOfBirth != null ? Timestamp.fromDate(dateOfBirth!) : null,
      'gender': gender,
      'height': height,
      'weight': weight,
      'bodyFat': bodyFat,
      'primaryGoal': primaryGoal,
      'targetWeight': targetWeight,
      'weeklyWorkoutGoal': weeklyWorkoutGoal,
      'preferredDuration': preferredDuration,
      'preferredDays': preferredDays,
      'preferredTime': preferredTime,
      'equipmentAvailable': equipmentAvailable,
      'experienceLevel': experienceLevel,
      'focusAreas': focusAreas,
      'notificationsEnabled': notificationsEnabled,
      'units': units,
      'theme': theme,
      'defaultRestTime': defaultRestTime,
    };
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? dateOfBirth,
    String? gender,
    double? height,
    double? weight,
    double? bodyFat,
    String? primaryGoal,
    double? targetWeight,
    int? weeklyWorkoutGoal,
    int? preferredDuration,
    List<String>? preferredDays,
    String? preferredTime,
    String? equipmentAvailable,
    String? experienceLevel,
    List<String>? focusAreas,
    bool? notificationsEnabled,
    String? units,
    String? theme,
    int? defaultRestTime,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      gender: gender ?? this.gender,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      bodyFat: bodyFat ?? this.bodyFat,
      primaryGoal: primaryGoal ?? this.primaryGoal,
      targetWeight: targetWeight ?? this.targetWeight,
      weeklyWorkoutGoal: weeklyWorkoutGoal ?? this.weeklyWorkoutGoal,
      preferredDuration: preferredDuration ?? this.preferredDuration,
      preferredDays: preferredDays ?? this.preferredDays,
      preferredTime: preferredTime ?? this.preferredTime,
      equipmentAvailable: equipmentAvailable ?? this.equipmentAvailable,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      focusAreas: focusAreas ?? this.focusAreas,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      units: units ?? this.units,
      theme: theme ?? this.theme,
      defaultRestTime: defaultRestTime ?? this.defaultRestTime,
    );
  }
}
