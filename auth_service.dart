import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../config/app_constants.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _currentUser;
  UserModel? _currentUserModel;
  String? _verificationId;
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  User? get currentUser => _currentUser;
  UserModel? get currentUserModel => _currentUserModel;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _currentUser != null;

  AuthService() {
    _initAuth();
  }

  // Initialize authentication state
  void _initAuth() {
    _auth.authStateChanges().listen((User? user) async {
      _currentUser = user;
      if (user != null) {
        await _loadUserModel(user.uid);
      } else {
        _currentUserModel = null;
      }
      notifyListeners();
    });
  }

  // Load user model from Firestore
  Future<void> _loadUserModel(String uid) async {
    try {
      final doc = await _firestore.collection(AppConstants.usersCollection).doc(uid).get();
      if (doc.exists) {
        _currentUserModel = UserModel.fromSnapshot(doc);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading user model: $e');
    }
  }

  // Send OTP to phone number
  Future<bool> sendOTP(String phoneNumber) async {
    _setLoading(true);
    _errorMessage = null;

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification (Android only)
          await _signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          _errorMessage = e.message ?? 'Verification failed';
          _setLoading(false);
          notifyListeners();
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _setLoading(false);
          notifyListeners();
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
      );
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  // Verify OTP code
  Future<bool> verifyOTP(String otp) async {
    if (_verificationId == null) {
      _errorMessage = 'Verification ID not found. Please request OTP again.';
      notifyListeners();
      return false;
    }

    _setLoading(true);
    _errorMessage = null;

    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otp,
      );

      await _signInWithCredential(credential);
      return true;
    } catch (e) {
      _errorMessage = 'Invalid OTP code';
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  // Sign in with credential
  Future<void> _signInWithCredential(PhoneAuthCredential credential) async {
    try {
      UserCredential userCredential = await _auth.signInWithCredential(credential);
      _currentUser = userCredential.user;

      if (_currentUser != null) {
        // Check if user exists in Firestore
        final userDoc = await _firestore
            .collection(AppConstants.usersCollection)
            .doc(_currentUser!.uid)
            .get();

        if (!userDoc.exists) {
          // Create new user in Firestore
          await _createUserInFirestore(_currentUser!);
        } else {
          // Update last seen
          await updateUserStatus('online');
        }

        await _loadUserModel(_currentUser!.uid);
      }

      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      _setLoading(false);
      notifyListeners();
    }
  }

  // Create new user in Firestore
  Future<void> _createUserInFirestore(User user) async {
    final now = DateTime.now();
    final newUser = UserModel(
      uid: user.uid,
      phoneNumber: user.phoneNumber ?? '',
      displayName: null,
      photoURL: null,
      bio: null,
      status: 'online',
      lastSeen: now,
      createdAt: now,
      updatedAt: now,
    );

    await _firestore
        .collection(AppConstants.usersCollection)
        .doc(user.uid)
        .set(newUser.toMap());

    _currentUserModel = newUser;
  }

  // Update user profile
  Future<bool> updateUserProfile({
    String? displayName,
    String? photoURL,
    String? bio,
  }) async {
    if (_currentUser == null) return false;

    try {
      final updates = <String, dynamic>{
        'updatedAt': DateTime.now().toIso8601String(),
      };

      if (displayName != null) updates['displayName'] = displayName;
      if (photoURL != null) updates['photoURL'] = photoURL;
      if (bio != null) updates['bio'] = bio;

      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUser!.uid)
          .update(updates);

      await _loadUserModel(_currentUser!.uid);
      return true;
    } catch (e) {
      debugPrint('Error updating profile: $e');
      return false;
    }
  }

  // Update user status (online, offline, away)
  Future<void> updateUserStatus(String status) async {
    if (_currentUser == null) return;

    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUser!.uid)
          .update({
        'status': status,
        'lastSeen': DateTime.now().toIso8601String(),
        'updatedAt': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Error updating status: $e');
    }
  }

  // Update privacy settings
  Future<bool> updatePrivacySettings(Map<String, dynamic> settings) async {
    if (_currentUser == null) return false;

    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUser!.uid)
          .update({
        'privacySettings': settings,
        'updatedAt': DateTime.now().toIso8601String(),
      });

      await _loadUserModel(_currentUser!.uid);
      return true;
    } catch (e) {
      debugPrint('Error updating privacy settings: $e');
      return false;
    }
  }

  // Block user
  Future<bool> blockUser(String userId) async {
    if (_currentUser == null) return false;

    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUser!.uid)
          .update({
        'blockedUsers': FieldValue.arrayUnion([userId]),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      await _loadUserModel(_currentUser!.uid);
      return true;
    } catch (e) {
      debugPrint('Error blocking user: $e');
      return false;
    }
  }

  // Unblock user
  Future<bool> unblockUser(String userId) async {
    if (_currentUser == null) return false;

    try {
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUser!.uid)
          .update({
        'blockedUsers': FieldValue.arrayRemove([userId]),
        'updatedAt': DateTime.now().toIso8601String(),
      });

      await _loadUserModel(_currentUser!.uid);
      return true;
    } catch (e) {
      debugPrint('Error unblocking user: $e');
      return false;
    }
  }

  // Delete account
  Future<bool> deleteAccount() async {
    if (_currentUser == null) return false;

    try {
      // Delete user data from Firestore
      await _firestore
          .collection(AppConstants.usersCollection)
          .doc(_currentUser!.uid)
          .delete();

      // Delete Firebase Auth account
      await _currentUser!.delete();

      _currentUser = null;
      _currentUserModel = null;
      notifyListeners();

      return true;
    } catch (e) {
      debugPrint('Error deleting account: $e');
      return false;
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await updateUserStatus('offline');
      await _auth.signOut();
      _currentUser = null;
      _currentUserModel = null;
      _verificationId = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error signing out: $e');
    }
  }

  // Set loading state
  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
