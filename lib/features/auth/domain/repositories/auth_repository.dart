import 'package:tunisia_explorer/features/auth/domain/entities/app_user.dart';
import 'package:tunisia_explorer/core/errors/result.dart';

/// Contract for authentication operations.
abstract class AuthRepository {
  /// Stream of auth state changes; emits null when signed out.
  Stream<AppUser?> authStateChanges();

  /// Current signed-in user, if any.
  AppUser? get currentUser;

  /// Sign in with email and password.
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  });

  /// Register a new account with email and password.
  Future<Result<AppUser>> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
    String? username,
    String? dateOfBirth,
  });

  /// Sign in with Google.
  Future<Result<AppUser>> signInWithGoogle();

  /// Sign in with Apple (iOS).
  Future<Result<AppUser>> signInWithApple();

  /// Sign out the current user.
  Future<Result<void>> signOut();

  /// Send password reset email.
  Future<Result<void>> sendPasswordResetEmail(String email);
}
