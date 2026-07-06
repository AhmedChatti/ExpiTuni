import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';
import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';

/// Onglet compte — connexion, admin, soumission de lieu.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;

    if (user == null) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              const ExpituniHeader(),
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.person_outline, size: 64, color: AppColors.primary),
                      const SizedBox(height: 16),
                      const Text('Connectez-vous pour accéder à votre compte'),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => context.push('/sign-in'),
                        child: const Text('Se connecter'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            const ExpituniHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.navHighlight,
                      backgroundImage: user.photoUrl != null ? NetworkImage(user.photoUrl!) : null,
                      child: user.photoUrl == null
                          ? Text(user.displayName[0], style: const TextStyle(color: AppColors.primary))
                          : null,
                    ),
                    title: Text(user.displayName),
                    subtitle: Text(user.email),
                  ),
                  ListTile(
                    leading: const Icon(Icons.add_location_alt, color: AppColors.primary),
                    title: const Text('Proposer un lieu'),
                    onTap: () => context.push('/submit-place'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.cloud_upload, color: AppColors.primary),
                    title: const Text('Charger des données exemple'),
                    subtitle: const Text('Dev : peupler Firestore'),
                    onTap: () => context.push('/admin'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications, color: AppColors.primary),
                    title: const Text('Notifications'),
                    onTap: () => context.push('/notifications'),
                  ),
                  if (user.isAdmin) ...[
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.admin_panel_settings, color: AppColors.primary),
                      title: const Text('Tableau de bord admin'),
                      onTap: () => context.push('/admin'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.fact_check, color: AppColors.primary),
                      title: const Text('File de modération'),
                      onTap: () => context.push('/admin/moderation'),
                    ),
                  ],
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.primary),
                    title: const Text('Se déconnecter'),
                    onTap: () async {
                      await ref.read(authRepositoryProvider).signOut();
                      if (context.mounted) {
                        AppFeedback.snack(context, 'Déconnecté. À bientôt !');
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
