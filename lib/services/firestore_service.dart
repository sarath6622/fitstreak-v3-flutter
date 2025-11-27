import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Get user document reference
  DocumentReference userDoc(String userId) {
    return _db.collection('users').doc(userId);
  }

  // Get workouts collection for a user
  CollectionReference workoutsCollection(String userId) {
    return userDoc(userId).collection('workouts');
  }

  // Get diet collection for a user
  CollectionReference dietCollection(String userId) {
    return userDoc(userId).collection('diet');
  }

  // Get exercises master collection
  CollectionReference get exercisesCollection {
    return _db.collection('exercises');
  }

  // Get user profile
  Future<Map<String, dynamic>?> getUserProfile(String userId) async {
    try {
      final doc = await userDoc(userId).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      print('Error getting user profile: $e');
      rethrow;
    }
  }

  // Create or update user profile
  Future<void> setUserProfile(String userId, Map<String, dynamic> data) async {
    try {
      await userDoc(userId).set(data, SetOptions(merge: true));
    } catch (e) {
      print('Error setting user profile: $e');
      rethrow;
    }
  }

  // Get workout by date (YYYY-MM-DD format)
  Future<Map<String, dynamic>?> getWorkoutByDate(
    String userId,
    String date,
  ) async {
    try {
      final doc = await workoutsCollection(userId).doc(date).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      print('Error getting workout: $e');
      rethrow;
    }
  }

  // Save workout
  Future<void> saveWorkout(
    String userId,
    String date,
    Map<String, dynamic> workoutData,
  ) async {
    try {
      await workoutsCollection(userId).doc(date).set(
            workoutData,
            SetOptions(merge: true),
          );
    } catch (e) {
      print('Error saving workout: $e');
      rethrow;
    }
  }

  // Save workout plan (AI generated)
  Future<void> saveWorkoutPlan(
    String userId,
    String date,
    Map<String, dynamic> planData,
  ) async {
    try {
      await workoutsCollection(userId)
          .doc(date)
          .collection('plans')
          .doc('current')
          .set(planData);
    } catch (e) {
      print('Error saving workout plan: $e');
      rethrow;
    }
  }

  // Get workout plan
  Future<Map<String, dynamic>?> getWorkoutPlan(
    String userId,
    String date,
  ) async {
    try {
      final doc = await workoutsCollection(userId)
          .doc(date)
          .collection('plans')
          .doc('current')
          .get();
      
      if (doc.exists) {
        return doc.data();
      }
      return null;
    } catch (e) {
      print('Error getting workout plan: $e');
      rethrow;
    }
  }

  // Get workouts in date range
  Future<List<QueryDocumentSnapshot>> getWorkoutsInRange(
    String userId,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final startDateStr = _formatDate(startDate);
      final endDateStr = _formatDate(endDate);

      final snapshot = await workoutsCollection(userId)
          .where(FieldPath.documentId, isGreaterThanOrEqualTo: startDateStr)
          .where(FieldPath.documentId, isLessThanOrEqualTo: endDateStr)
          .get();

      return snapshot.docs;
    } catch (e) {
      print('Error getting workouts in range: $e');
      rethrow;
    }
  }

  // Get all exercises (global)
  Future<List<QueryDocumentSnapshot>> getAllExercises() async {
    try {
      final snapshot = await _db.collection('exercises').get();
      return snapshot.docs;
    } catch (e) {
      print('Error getting exercises: $e');
      return [];
    }
  }

  // Get user-specific exercises
  Future<List<QueryDocumentSnapshot>> getUserExercises(String userId) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('exercises')
          .get();
      return snapshot.docs;
    } catch (e) {
      print('Error getting user exercises: $e');
      return [];
    }
  }

  // Get diet by date
  Future<Map<String, dynamic>?> getDietByDate(
    String userId,
    String date,
  ) async {
    try {
      final doc = await dietCollection(userId).doc(date).get();
      if (doc.exists) {
        return doc.data() as Map<String, dynamic>?;
      }
      return null;
    } catch (e) {
      print('Error getting diet: $e');
      rethrow;
    }
  }

  // Save diet
  Future<void> saveDiet(
    String userId,
    String date,
    Map<String, dynamic> dietData,
  ) async {
    try {
      await dietCollection(userId).doc(date).set(
            dietData,
            SetOptions(merge: true),
          );
    } catch (e) {
      print('Error saving diet: $e');
      rethrow;
    }
  }

  // Helper function to format date as YYYY-MM-DD
  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  // Stream workouts for real-time updates
  Stream<QuerySnapshot> streamWorkouts(String userId) {
    return workoutsCollection(userId).snapshots();
  }

  // Delete workout
  Future<void> deleteWorkout(String userId, String date) async {
    try {
      await workoutsCollection(userId).doc(date).delete();
    } catch (e) {
      print('Error deleting workout: $e');
      rethrow;
    }
  }
}
