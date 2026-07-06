import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/user_profile_repository.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';

final userProfileProvider = StreamProvider<UserProfileData?>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream.value(null);

  return FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .snapshots()
      .map((doc) {
    if (!doc.exists) return const UserProfileData();
    return UserProfileData.fromFirestore(doc.data() ?? {});
  });
});
