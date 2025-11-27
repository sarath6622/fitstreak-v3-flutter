import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';
import '../models/body_measurements.dart';
import '../services/user_profile_service.dart';

class UserProfileProvider extends ChangeNotifier {
  final UserProfileService _profileService = UserProfileService();
  
  UserProfile? _userProfile;
  List<BodyMeasurements> _measurements = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  UserProfile? get userProfile => _userProfile;
  List<BodyMeasurements> get measurements => _measurements;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadUserProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _userProfile = await _profileService.getUserProfile(user.uid);
      
      // If profile doesn't exist, create a basic one
      if (_userProfile == null) {
        _userProfile = UserProfile(
          uid: user.uid,
          email: user.email ?? '',
          displayName: user.displayName,
          photoUrl: user.photoURL,
          createdAt: DateTime.now(),
        );
        await _profileService.createUserProfile(_userProfile!);
      }
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateProfile(UserProfile profile) async {
    try {
      await _profileService.updateUserProfile(profile);
      _userProfile = profile;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> loadMeasurements() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      _measurements = await _profileService.getBodyMeasurements(user.uid);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> addMeasurement(BodyMeasurements measurement) async {
    try {
      await _profileService.addBodyMeasurement(measurement);
      await loadMeasurements();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateMeasurement(BodyMeasurements measurement) async {
    try {
      await _profileService.updateBodyMeasurement(measurement);
      await loadMeasurements();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteMeasurement(String measurementId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await _profileService.deleteBodyMeasurement(user.uid, measurementId);
      await loadMeasurements();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }
}
