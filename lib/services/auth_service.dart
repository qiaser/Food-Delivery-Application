

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../data/models/user_model.dart';
import '../utils/app_constants.dart';

class AuthService extends GetxService {
  final _storage = GetStorage();
  final Rx<UserModel?> currentUser = Rx<UserModel?>(null);

  // Firebase Auth instance
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  // Google Sign-In — v6 stable API
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  bool get isLoggedIn => currentUser.value != null;

  Future<AuthService> init() async {
    // Listen to Firebase auth state changes
    // If user was previously signed in, restore session automatically
    _firebaseAuth.authStateChanges().listen((firebaseUser) {
      if (firebaseUser != null && currentUser.value == null) {
        // Firebase has a session but app state doesn't — restore it
        _loadUser();
      }
    });
    _loadUser();
    return this;
  }

  void _loadUser() {
    final userJson = _storage.read<String>(AppConstants.userKey);
    if (userJson != null) {
      try {
        currentUser.value = UserModel.fromJsonString(userJson);
      } catch (_) {
        currentUser.value = null;
      }
    }
  }

  Future<bool> loginWithGoogle() async {
    await _googleSignIn.signOut();
    final googleAccount = await _googleSignIn.signIn();

    // User dismissed the picker without selecting
    if (googleAccount == null) return false;

    // Step 2: Get the auth tokens from Google
    final googleAuth = await googleAccount.authentication;

    if (googleAuth.idToken == null) {
      throw Exception('Google Sign-In failed: could not get ID token');
    }

    // Step 3: Create a Firebase credential from the Google tokens
    final credential = GoogleAuthProvider.credential(
      idToken: googleAuth.idToken,
      accessToken: googleAuth.accessToken,
    );

    // Step 4: Sign in to Firebase — this creates/updates the user in
    // Firebase Console → Authentication → Users
    final userCredential =
        await _firebaseAuth.signInWithCredential(credential);
    final firebaseUser = userCredential.user;

    if (firebaseUser == null) {
      throw Exception('Firebase sign-in failed');
    }

    // Step 5: Build our app's UserModel from the Firebase user
    final user = UserModel(
      id: firebaseUser.uid,              // Firebase UID
      name: firebaseUser.displayName ?? googleAccount.displayName ?? googleAccount.email.split('@')[0],
      email: firebaseUser.email ?? googleAccount.email,
      photoUrl: firebaseUser.photoURL ?? googleAccount.photoUrl,
      createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
    );

    await _saveUser(user);
    return true;
  }

  /// Email/password sign-in via Firebase Authentication.
  Future<bool> loginWithEmail(String email, String password) async {
    try {
      final userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final firebaseUser = userCredential.user;
      if (firebaseUser == null) return false;

      final user = UserModel(
        id: firebaseUser.uid,
        name: firebaseUser.displayName ?? email.split('@')[0],
        email: firebaseUser.email ?? email,
        photoUrl: firebaseUser.photoURL,
        createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
      );
      await _saveUser(user);
      return true;
    } on FirebaseAuthException catch (e) {
      throw Exception(_firebaseErrorMessage(e.code));
    }
  }

  /// Email/password registration via Firebase Authentication.
  Future<bool> register(String name, String email, String password) async {
    try {
      final userCredential =
          await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final firebaseUser = userCredential.user;
      if (firebaseUser == null) return false;

      // Update Firebase display name
      await firebaseUser.updateDisplayName(name);

      final user = UserModel(
        id: firebaseUser.uid,
        name: name,
        email: firebaseUser.email ?? email,
        createdAt: firebaseUser.metadata.creationTime ?? DateTime.now(),
      );
      await _saveUser(user);
      return true;
    } on FirebaseAuthException catch (e) {
      throw Exception(_firebaseErrorMessage(e.code));
    }
  }

  Future<void> _saveUser(UserModel user) async {
    currentUser.value = user;
    await _storage.write(AppConstants.userKey, user.toJsonString());
    await _storage.write(AppConstants.tokenKey, 'token_${user.id}');
  }

  Future<void> updateProfile(UserModel updatedUser) async {
    // Also update Firebase display name if changed
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser != null) {
      await firebaseUser.updateDisplayName(updatedUser.name);
      if (updatedUser.photoUrl != null) {
        await firebaseUser.updatePhotoURL(updatedUser.photoUrl);
      }
    }
    await _saveUser(updatedUser);
  }

  Future<void> logout() async {
    // Sign out from Google if that was the sign-in method
    final isGoogleUser = _googleSignIn.currentUser != null;
    if (isGoogleUser) {
      await _googleSignIn.signOut();
    }
    // Sign out from Firebase
    await _firebaseAuth.signOut();
    // Clear local storage
    currentUser.value = null;
    await _storage.remove(AppConstants.userKey);
    await _storage.remove(AppConstants.tokenKey);
  }

  /// Maps Firebase error codes to user-friendly messages.
  String _firebaseErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password. Please try again.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection. Please check your network.';
      default:
        return 'Sign-in failed. Please try again.';
    }
  }
}
