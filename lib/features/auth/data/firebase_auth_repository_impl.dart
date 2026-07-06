import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:tunisia_explorer/core/constants/admin_config.dart';
import 'package:tunisia_explorer/core/errors/failures.dart';
import 'package:tunisia_explorer/core/errors/result.dart';
import 'package:tunisia_explorer/features/admin/data/admin_service.dart';
import 'package:tunisia_explorer/features/auth/domain/entities/app_user.dart';
import 'package:tunisia_explorer/features/auth/domain/repositories/auth_repository.dart';
import 'user_profile_repository.dart';

/// Firebase-backed authentication repository.
class FirebaseAuthRepositoryImpl implements AuthRepository {
  FirebaseAuthRepositoryImpl({
    required FirebaseAuth firebaseAuth,
    required GoogleSignIn googleSignIn,
    required FirebaseFirestore firestore,
    required UserProfileRepository userProfileRepository,
    AdminService? adminService,
  })  : _auth = firebaseAuth,
        _googleSignIn = googleSignIn,
        _firestore = firestore,
        _userProfileRepository = userProfileRepository,
        _adminService = adminService ?? AdminService();

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FirebaseFirestore _firestore;
  final UserProfileRepository _userProfileRepository;
  final AdminService _adminService;

  @override
  Stream<AppUser?> authStateChanges() {
    return _auth.authStateChanges().asyncMap(_mapFirebaseUser);
  }

  @override
  AppUser? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'Explorer',
      photoUrl: user.photoURL,
      role: UserRole.user,
      isPremium: false,
    );
  }

  @override
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = await _mapFirebaseUser(credential.user);
      if (user == null) return const Error(AuthFailure('Échec de la connexion'));
      return Success(user);
    } on FirebaseAuthException catch (e) {
      return Error(AuthFailure(_authMessage(e)));
    } catch (e) {
      return Error(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Result<AppUser>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    String? username,
    String? dateOfBirth,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final name = displayName.trim();
      await credential.user?.updateDisplayName(name);
      final uid = credential.user!.uid;

      if (username != null && dateOfBirth != null) {
        await _userProfileRepository.saveSignupFields(
          uid: uid,
          email: email.trim(),
          displayName: name,
          username: username.trim(),
          dateOfBirth: dateOfBirth,
        );
      }

      final user = await _mapFirebaseUser(credential.user);
      if (user == null) return const Error(AuthFailure('Échec de l\'inscription'));
      return Success(user);
    } on FirebaseAuthException catch (e) {
      return Error(AuthFailure(_authMessage(e)));
    } catch (e) {
      return Error(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Result<AppUser>> signInWithGoogle() async {
    try {
      final UserCredential userCredential;

      if (kIsWeb) {
        // Firebase popup avoids origin_mismatch from google_sign_in on localhost.
        final provider = GoogleAuthProvider();
        provider.setCustomParameters({'prompt': 'select_account'});
        userCredential = await _auth.signInWithPopup(provider);
      } else {
        final googleUser = await _googleSignIn.signIn();
        if (googleUser == null) {
          return const Error(AuthFailure('Connexion Google annulée'));
        }
        final googleAuth = await googleUser.authentication;
        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        userCredential = await _auth.signInWithCredential(credential);
      }

      final user = await _mapFirebaseUser(userCredential.user);
      if (user == null) return const Error(AuthFailure('Échec de la connexion Google'));
      return Success(user);
    } on FirebaseAuthException catch (e) {
      return Error(AuthFailure(_authMessage(e)));
    } catch (e) {
      return Error(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Result<AppUser>> signInWithApple() async {
    return const Error(AuthFailure('Apple Sign-In nécessite la configuration iOS'));
  }

  @override
  Future<Result<void>> signOut() async {
    try {
      await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
      return const Success(null);
    } catch (e) {
      return Error(AuthFailure(e.toString()));
    }
  }

  @override
  Future<Result<void>> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return const Success(null);
    } on FirebaseAuthException catch (e) {
      return Error(AuthFailure(_authMessage(e)));
    }
  }

  String _authMessage(FirebaseAuthException e) {
    return switch (e.code) {
      'popup-closed-by-user' => 'Fenêtre Google fermée',
      'account-exists-with-different-credential' => 'Un compte existe déjà avec cet e-mail',
      'invalid-credential' => 'Identifiants invalides',
      'email-already-in-use' => 'Cet e-mail est déjà utilisé',
      'weak-password' => 'Mot de passe trop faible',
      'user-not-found' => 'Aucun compte avec cet e-mail',
      'wrong-password' => 'Mot de passe incorrect',
      _ => e.message ?? 'Erreur d\'authentification',
    };
  }

  Future<AppUser?> _mapFirebaseUser(User? user) async {
    if (user == null) return null;

    await _userProfileRepository.syncFromAuth(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'Explorer',
      photoUrl: user.photoURL,
    );

    var role = UserRole.user;
    var isPremium = false;

    try {
      if (AdminConfig.isBootstrapAdmin(user.email)) {
        final token = await user.getIdTokenResult();
        if (token.claims?['role'] != 'admin') {
          try {
            await _adminService.claimAdminRole();
          } catch (_) {}
        }
      }

      final token = await user.getIdTokenResult(true);
      final claims = token.claims ?? {};
      if (claims['role'] == 'admin') role = UserRole.admin;
      if (claims['premium'] == true) isPremium = true;

      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final data = doc.data() ?? {};
        if (data['role'] == 'admin') role = UserRole.admin;
        if (data['isPremium'] == true) isPremium = true;
      }
    } catch (_) {}

    return AppUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName ?? 'Explorer',
      photoUrl: user.photoURL,
      role: role,
      isPremium: isPremium,
    );
  }
}
