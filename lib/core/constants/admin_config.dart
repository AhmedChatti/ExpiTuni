import 'package:cloud_firestore/cloud_firestore.dart';

/// Emails allowed to become admin (must match Cloud Function `ADMIN_EMAILS`).
abstract final class AdminConfig {
  static const bootstrapEmails = [
    'chattiahmedd@gmail.com',
  ];

  static bool isBootstrapAdmin(String? email) {
    if (email == null) return false;
    return bootstrapEmails.contains(email.trim().toLowerCase());
  }
}
