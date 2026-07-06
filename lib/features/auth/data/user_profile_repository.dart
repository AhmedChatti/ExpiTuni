import 'package:cloud_firestore/cloud_firestore.dart';

/// User profile fields stored in Firestore `users/{uid}`.
class UserProfileData {
  const UserProfileData({
    this.profileSetupComplete = false,
    this.username,
    this.dateOfBirth,
    this.travelerType,
    this.travelerTypeOther,
    this.primaryInterest,
    this.primaryInterestOther,
    this.companionType,
    this.companionTypeOther,
    this.homeCity,
    this.homeCityOther,
  });

  final bool profileSetupComplete;
  final String? username;
  final String? dateOfBirth;
  final String? travelerType;
  final String? travelerTypeOther;
  final String? primaryInterest;
  final String? primaryInterestOther;
  final String? companionType;
  final String? companionTypeOther;
  final String? homeCity;
  final String? homeCityOther;

  factory UserProfileData.fromFirestore(Map<String, dynamic> data) {
    return UserProfileData(
      profileSetupComplete: data['profileSetupComplete'] == true,
      username: data['username'] as String?,
      dateOfBirth: data['dateOfBirth'] as String?,
      travelerType: data['travelerType'] as String?,
      travelerTypeOther: data['travelerTypeOther'] as String?,
      primaryInterest: data['primaryInterest'] as String?,
      primaryInterestOther: data['primaryInterestOther'] as String?,
      companionType: data['companionType'] as String?,
      companionTypeOther: data['companionTypeOther'] as String?,
      homeCity: data['homeCity'] as String?,
      homeCityOther: data['homeCityOther'] as String?,
    );
  }

  Map<String, dynamic> toFirestore() => {
        if (username != null) 'username': username,
        if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
        if (travelerType != null) 'travelerType': travelerType,
        if (travelerTypeOther != null) 'travelerTypeOther': travelerTypeOther,
        if (primaryInterest != null) 'primaryInterest': primaryInterest,
        if (primaryInterestOther != null) 'primaryInterestOther': primaryInterestOther,
        if (companionType != null) 'companionType': companionType,
        if (companionTypeOther != null) 'companionTypeOther': companionTypeOther,
        if (homeCity != null) 'homeCity': homeCity,
        if (homeCityOther != null) 'homeCityOther': homeCityOther,
        'profileSetupComplete': profileSetupComplete,
        'updatedAt': FieldValue.serverTimestamp(),
      };

  UserProfileData copyWith({
    bool? profileSetupComplete,
    String? username,
    String? dateOfBirth,
    String? travelerType,
    String? travelerTypeOther,
    String? primaryInterest,
    String? primaryInterestOther,
    String? companionType,
    String? companionTypeOther,
    String? homeCity,
    String? homeCityOther,
  }) {
    return UserProfileData(
      profileSetupComplete: profileSetupComplete ?? this.profileSetupComplete,
      username: username ?? this.username,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      travelerType: travelerType ?? this.travelerType,
      travelerTypeOther: travelerTypeOther ?? this.travelerTypeOther,
      primaryInterest: primaryInterest ?? this.primaryInterest,
      primaryInterestOther: primaryInterestOther ?? this.primaryInterestOther,
      companionType: companionType ?? this.companionType,
      companionTypeOther: companionTypeOther ?? this.companionTypeOther,
      homeCity: homeCity ?? this.homeCity,
      homeCityOther: homeCityOther ?? this.homeCityOther,
    );
  }
}

class UserProfileRepository {
  UserProfileRepository(this._firestore);

  final FirebaseFirestore _firestore;

  Future<void> saveSignupFields({
    required String uid,
    required String username,
    required String dateOfBirth,
  }) async {
    await _ensureDoc(uid);
    await _firestore.collection('users').doc(uid).set({
      'username': username,
      'dateOfBirth': dateOfBirth,
      'profileSetupComplete': false,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> completeProfileSetup({
    required String uid,
    required UserProfileData data,
  }) async {
    await _ensureDoc(uid);
    await _firestore.collection('users').doc(uid).set(
          data.copyWith(profileSetupComplete: true).toFirestore(),
          SetOptions(merge: true),
        );
  }

  Future<void> _ensureDoc(String uid) async {
    final ref = _firestore.collection('users').doc(uid);
    final doc = await ref.get();
    if (!doc.exists) {
      await ref.set({
        'uid': uid,
        'role': 'user',
        'isPremium': false,
        'isBanned': false,
        'profileSetupComplete': false,
        'joinedAt': FieldValue.serverTimestamp(),
      });
    }
  }
}
