import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import 'package:tunisia_explorer/core/constants/google_auth_config.dart';
import 'package:tunisia_explorer/core/providers/user_profile_repo_provider.dart';
import 'package:tunisia_explorer/features/auth/data/firebase_auth_repository_impl.dart';
import 'package:tunisia_explorer/features/auth/domain/entities/app_user.dart';
import 'package:tunisia_explorer/features/auth/domain/repositories/auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return FirebaseAuthRepositoryImpl(
    firebaseAuth: FirebaseAuth.instance,
    googleSignIn: GoogleSignIn(
      clientId: kIsWeb ? GoogleAuthConfig.webClientId : null,
    ),
    firestore: FirebaseFirestore.instance,
    userProfileRepository: ref.watch(userProfileRepositoryProvider),
  );
});

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges();
});
