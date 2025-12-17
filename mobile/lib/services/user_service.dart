import 'package:flutter/foundation.dart';
import 'api_service.dart';

class UserService extends ChangeNotifier {
  Map<String, dynamic>? _userData;
  bool _isLoading = false;

  Map<String, dynamic>? get userData => _userData;
  bool get isLoading => _isLoading;
  
  // Check if user profile is complete
  bool get isProfileComplete {
    if (_userData == null) return false;
    // If profileCompleted is explicitly false, profile is not complete
    if (_userData!['profileCompleted'] == false) return false;
    // If profileCompleted is true, profile is complete
    if (_userData!['profileCompleted'] == true) return true;
    // If profileCompleted is null/undefined, check if all required fields are present
    return _userData!['age'] != null &&
           _userData!['weight'] != null &&
           _userData!['height'] != null &&
           _userData!['biologicalSex'] != null;
  }

  // Get user from backend
  Future<bool> fetchUser({String? email, String? firebaseUid}) async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = await ApiService.getUser(
        email: email,
        firebaseUid: firebaseUid,
      );

      if (user != null) {
        _userData = user;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('Error fetching user: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Update user profile
  Future<bool> updateProfile({
    required String firebaseUid,
    int? age,
    double? weight,
    double? height,
    String? biologicalSex,
    Map<String, bool>? medicalConditions,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final updatedUser = await ApiService.updateUserProfile(
        firebaseUid: firebaseUid,
        age: age,
        weight: weight,
        height: height,
        biologicalSex: biologicalSex,
        medicalConditions: medicalConditions,
      );

      if (updatedUser != null) {
        _userData = updatedUser;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Clear user data
  void clear() {
    _userData = null;
    notifyListeners();
  }
}

