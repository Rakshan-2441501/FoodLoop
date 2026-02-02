import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:food_loop/models/data_models.dart' as model;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email'],
  );

  // Stream of auth changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Sign Up with Email & Password
  Future<UserCredential?> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required model.UserRole role,
  }) async {
    try {
      // 1. Create Auth User
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Create Firestore User Profile
      if (result.user != null) {
        await _saveUserToFirestore(result.user!, name, role);
      }
      
      return result;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? "An error occurred during sign up.";
    }
  }

  // Login with Email & Password
  Future<UserCredential?> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw e.message ?? "An error occurred during login.";
    }
  }

  // Google Sign In
  Future<UserCredential?> signInWithGoogle(model.UserRole role) async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return null; // Canceled

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final AuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      
      // Check if user exists in Firestore, if not create
      if (result.user != null) {
        final doc = await _db.collection('users').doc(result.user!.uid).get();
        if (!doc.exists) {
           await _saveUserToFirestore(result.user!, googleUser.displayName ?? "User", role);
        }
      }

      return result;
    } catch (e) {
      throw e.toString();
    }
  }

  // Apple Sign In
  Future<UserCredential?> signInWithApple(model.UserRole role) async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      final OAuthProvider oAuthProvider = OAuthProvider('apple.com');
      final AuthCredential credential = oAuthProvider.credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );

      UserCredential result = await _auth.signInWithCredential(credential);

      if (result.user != null) {
        final doc = await _db.collection('users').doc(result.user!.uid).get();
        if (!doc.exists) {
            String name = (appleCredential.givenName != null) 
                ? "${appleCredential.givenName} ${appleCredential.familyName}" 
                : "Apple User";
           await _saveUserToFirestore(result.user!, name, role);
        }
      }
      return result;
    } catch (e) {
      throw e.toString();
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // Helper: Save User to Firestore
  Future<void> _saveUserToFirestore(User user, String name, model.UserRole role) async {
    try {
      await _db.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'name': name,
        'email': user.email,
        'role': role.toString().split('.').last, // 'buyer' or 'partner'
        'createdAt': FieldValue.serverTimestamp(),
        'latitude': 0.0,
        'longitude': 0.0,
        'favorites': [],
      }).timeout(const Duration(seconds: 10), onTimeout: () {
        throw "Database write timed out. Internet issue?";
      });
    } catch (e) {
      debugPrint("Firestore save error: $e");
      // Don't block sign up if firestore fails, just log it. 
      // The user is authenticated in Auth, which is most important.
    }
  }

  // Fetch Role
  Future<model.UserRole> getUserRole() async {
    if (_auth.currentUser == null) return model.UserRole.buyer;
    
    // Admin Override
    if (_auth.currentUser!.email == 'admin@foodloop.com') {
      // Return a special indicator or handle in UI. For now, we assume admin is separate logic
      // But typically we'd store 'role': 'admin' in firestore
    }

    try {
      DocumentSnapshot doc = await _db.collection('users').doc(_auth.currentUser!.uid).get();
      if (doc.exists && doc.data() != null) {
        String roleStr = (doc.data() as Map<String, dynamic>)['role'] ?? 'buyer';
        return roleStr == 'partner' ? model.UserRole.partner : model.UserRole.buyer;
      }
    } catch (e) {
      debugPrint("Error fetching role: $e");
    }
    return model.UserRole.buyer;
  }
}
