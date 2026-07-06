/// User role stored in custom claims and mirrored in Firestore.
enum UserRole {
  admin,
  user,
}

/// Supported app languages.
enum AppLanguage {
  ar,
  fr,
  en,
}

/// Pure domain entity representing an authenticated user.
class AppUser {
  const AppUser({
    required this.uid,
    required this.email,
    required this.displayName,
    required this.role,
    required this.isPremium,
    this.photoUrl,
    this.preferredLanguage = AppLanguage.ar,
    this.isBanned = false,
  });

  final String uid;
  final String email;
  final String displayName;
  final String? photoUrl;
  final UserRole role;
  final bool isPremium;
  final AppLanguage preferredLanguage;
  final bool isBanned;

  bool get isAdmin => role == UserRole.admin;
}
