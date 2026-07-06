import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/providers/auth_providers.dart';

final adminServiceProvider = Provider<AdminService>((ref) => AdminService());

/// Calls Cloud Functions for admin role management.
class AdminService {
  AdminService({FirebaseFunctions? functions, FirebaseAuth? auth})
      : _functions = functions ?? FirebaseFunctions.instanceFor(region: 'europe-west1'),
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFunctions _functions;
  final FirebaseAuth _auth;

  /// Promote the signed-in user if their email is whitelisted server-side.
  Future<void> claimAdminRole() async {
    final callable = _functions.httpsCallable('claimAdminRole');
    await callable.call<Map<String, dynamic>>();
    await _auth.currentUser?.getIdToken(true);
  }
}
