import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'api_service.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  
  // Note: Ensure this client ID matches the "Web client (auto created by Google Service)"
  // in your Google Cloud Console, not the Android/iOS specific client IDs.
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId: '163507372430-e1c3edms392g8op420daicgva593f39u.apps.googleusercontent.com',
  );

  User? _user;
  bool _isLoading = false;
  bool _isInitializing = true;

  User? get currentUser => _user;
  bool get isLoading => _isLoading;
  bool get isInitializing => _isInitializing;

  AuthService() {
    // Initialize immediately with current state if available
    _user = _auth.currentUser;
    _isInitializing = false; // Set to false immediately since we've checked currentUser
    
    // THE GOLDEN RULE: Only this listener is allowed to update _user
    _auth.authStateChanges().listen((User? user) async {
      debugPrint('Auth state changed: ${user?.email ?? "null"}');
      _user = user;
      _isInitializing = false;
      
      // Sync user with backend after authentication
      if (user != null) {
        _syncUserWithBackend(user);
      }
      
      notifyListeners();
    });
  }

  // --- Helper to handle loading state ---
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  Future<String?> signUp(String email, String password) async {
    _setLoading(true);
    try {
      await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // DO NOT set _user here. The listener above will do it.
      return null;
    } on FirebaseAuthException catch (e) {
      return _handleAuthException(e);
    } catch (e) {
      return 'An unexpected error occurred: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> signIn(String email, String password) async {
    _setLoading(true);
    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      // DO NOT set _user here. The listener above will do it.
      return null;
    } on FirebaseAuthException catch (e) {
      return _handleAuthException(e);
    } catch (e) {
      return 'An unexpected error occurred: ${e.toString()}';
    } finally {
      _setLoading(false);
    }
  }

  Future<String?> signInWithGoogle() async {
    _setLoading(true);
    try {
      // 1. Force clear old state
      try {
        await _googleSignIn.disconnect();
        await _googleSignIn.signOut();
      } catch (_) {}

      // 2. Start interactive sign-in
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // User canceled

      // 3. Get auth details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // 4. Create credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 5. Sign in to Firebase
      await _auth.signInWithCredential(credential);

      return null;

    } on FirebaseAuthException catch (e) {
      return _handleAuthException(e);
    } on PlatformException catch (e) {
      if (e.code == 'sign_in_canceled') return null;
      if (e.message?.contains('10') ?? false) {
        return 'Configuration Error (SHA-1). Check Firebase Console.';
      }
      return 'Google Sign-In failed: ${e.message}';
    } catch (e) {
      // --- CRITICAL FIX START ---
      // The logs show Firebase succeeds ("Notifying auth state listeners") 
      // even if the plugin crashes afterwards.
      // If we have a user now, IGNORE the error and return success.
      if (_auth.currentUser != null) {
        debugPrint('Recovered from Google Sign-In crash because user is signed in. Error was: $e');
        return null; 
      }
      // --- CRITICAL FIX END ---

      if (e.toString().contains('PigeonUserDetails') || e.toString().contains('type cast')) {
         return 'System error during sign in. Please restart the app completely.';
      }
      return 'An unexpected error occurred.';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.disconnect(); 
      await _googleSignIn.signOut();
    } catch (_) {}
    await _auth.signOut();
    // No need to set _user = null; the listener handles it.
  }

  // Sync user with backend after authentication
  Future<void> _syncUserWithBackend(User user) async {
    try {
      if (user.email != null && user.uid.isNotEmpty) {
        await ApiService.createOrGetUser(
          email: user.email!,
          firebaseUid: user.uid,
        );
        debugPrint('User synced with backend: ${user.email}');
      }
    } catch (e) {
      debugPrint('Error syncing user with backend: $e');
      // Don't throw - this is a background operation
    }
  }

  String _handleAuthException(FirebaseAuthException e) {
    debugPrint('Auth Error: ${e.code}');
    switch (e.code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'email-already-in-use':
        return 'Email is already registered.';
      case 'user-disabled':
        return 'Account disabled.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}