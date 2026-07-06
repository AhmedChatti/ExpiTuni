import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _profileSetupKey = 'profile_setup_complete';

/// Local cache so profile setup doesn't loop while Firestore syncs.
final profileSetupLocalProvider =
    StateNotifierProvider<ProfileSetupLocalNotifier, bool>((ref) {
  return ProfileSetupLocalNotifier();
});

class ProfileSetupLocalNotifier extends StateNotifier<bool> {
  ProfileSetupLocalNotifier() : super(false) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_profileSetupKey) ?? false;
  }

  Future<void> markComplete() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_profileSetupKey, true);
  }

  Future<void> reset() async {
    state = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_profileSetupKey);
  }

  Future<void> syncFromRemote(bool remoteComplete) async {
    if (remoteComplete && !state) {
      await markComplete();
    }
  }
}
