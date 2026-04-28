import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/user_model.dart';
import '../core/constants.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;
  String? get currentUid => _auth.currentUser?.uid;

  // Email/Password Sign Up
  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await cred.user?.updateDisplayName(displayName);

    final user = UserModel(
      uid: cred.user!.uid,
      displayName: displayName,
      username: username.toLowerCase().trim(),
      email: email,
      createdAt: DateTime.now(),
      lastSeen: DateTime.now(),
    );
    await _db
        .collection(AppConstants.usersCol)
        .doc(cred.user!.uid)
        .set(user.toMap());

    return cred;
  }

  // Email/Password Sign In
  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  // Google Sign In — uses signInWithPopup on web, google_sign_in on mobile
  Future<UserCredential?> signInWithGoogle() async {
    UserCredential cred;

    if (kIsWeb) {
      // Web: use Firebase's built-in popup (no google_sign_in package needed)
      final provider = GoogleAuthProvider();
      provider.addScope('email');
      provider.addScope('profile');
      cred = await _auth.signInWithPopup(provider);
    } else {
      // Mobile: use google_sign_in package
      final googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) return null;
      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      cred = await _auth.signInWithCredential(credential);
    }

    // Create or update user document in Firestore
    final docRef = _db.collection(AppConstants.usersCol).doc(cred.user!.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      final baseName = cred.user!.displayName ?? 'User';
      final username = baseName.toLowerCase().replaceAll(' ', '_') +
          cred.user!.uid.substring(0, 4);
      final user = UserModel(
        uid: cred.user!.uid,
        displayName: baseName,
        username: username,
        email: cred.user!.email ?? '',
        avatarUrl: cred.user!.photoURL ?? '',
        createdAt: DateTime.now(),
        lastSeen: DateTime.now(),
      );
      await docRef.set(user.toMap());
    } else {
      await docRef.update({'lastSeen': FieldValue.serverTimestamp()});
    }

    return cred;
  }

  // Sign Out
  Future<void> signOut() async {
    if (!kIsWeb) {
      try { await GoogleSignIn().signOut(); } catch (_) {}
    }
    await _auth.signOut();
  }

  // Password Reset
  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  // Fetch current user model
  Future<UserModel?> fetchCurrentUser() async {
    final uid = currentUid;
    if (uid == null) return null;
    final doc = await _db.collection(AppConstants.usersCol).doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromDoc(doc);
  }

  // Check username availability
  Future<bool> isUsernameAvailable(String username) async {
    final q = await _db
        .collection(AppConstants.usersCol)
        .where('username', isEqualTo: username.toLowerCase())
        .limit(1)
        .get();
    return q.docs.isEmpty;
  }
}
