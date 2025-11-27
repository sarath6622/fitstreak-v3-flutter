import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';
import '../models/body_measurements.dart';

class UserProfileService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // User Profile Operations
  Future<UserProfile?> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserProfile.fromFirestore(doc);
      }
      return null;
    } catch (e) {

      return null;
    }
  }

  Future<void> updateUserProfile(UserProfile profile) async {
    try {
      await _firestore
          .collection('users')
          .doc(profile.uid)
          .set(profile.toFirestore(), SetOptions(merge: true));
    } catch (e) {

      rethrow;
    }
  }

  Future<void> createUserProfile(UserProfile profile) async {
    try {
      await _firestore
          .collection('users')
          .doc(profile.uid)
          .set(profile.toFirestore());
    } catch (e) {

      rethrow;
    }
  }

  // Body Measurements Operations
  Future<List<BodyMeasurements>> getBodyMeasurements(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .doc(userId)
          .collection('measurements')
          .orderBy('date', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => BodyMeasurements.fromFirestore(doc))
          .toList();
    } catch (e) {

      return [];
    }
  }

  Future<void> addBodyMeasurement(BodyMeasurements measurement) async {
    try {
      await _firestore
          .collection('users')
          .doc(measurement.userId)
          .collection('measurements')
          .add(measurement.toFirestore());
    } catch (e) {

      rethrow;
    }
  }

  Future<void> updateBodyMeasurement(BodyMeasurements measurement) async {
    try {
      await _firestore
          .collection('users')
          .doc(measurement.userId)
          .collection('measurements')
          .doc(measurement.id)
          .update(measurement.toFirestore());
    } catch (e) {

      rethrow;
    }
  }

  Future<void> deleteBodyMeasurement(String userId, String measurementId) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('measurements')
          .doc(measurementId)
          .delete();
    } catch (e) {

      rethrow;
    }
  }
}
