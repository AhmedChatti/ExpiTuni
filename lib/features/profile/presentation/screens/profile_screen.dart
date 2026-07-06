import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tunisia_explorer/app/router/app_router.dart';
import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/providers/app_providers.dart';
import 'package:tunisia_explorer/core/providers/profile_setup_local_provider.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';
import 'package:tunisia_explorer/features/admin/data/admin_service.dart';
import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';

/// Onglet compte — options utilisateur et section admin séparée.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _claimAdmin(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(adminServiceProvider).claimAdminRole();
      ref.invalidate(authStateProvider);
      if (context.mounted) {
        AppFeedback.snack(context, 'Compte administrateur activé !');
      }
    } catch (e) {
      if (context.mounted) {
        AppFeedback.snack(
          context,
          'Accès refusé — cet e-mail n\'est pas autorisé comme admin.',
          isError: true,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final pending = ref.watch(pendingSubmissionsProvider);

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

    final pendingCount = pending.valueOrNull?.length ?? 0;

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
                    trailing: Chip(
                      label: Text(
                        user.isAdmin ? 'Administrateur' : 'Utilisateur',
                        style: TextStyle(
                          color: user.isAdmin ? Colors.white : AppColors.primary,
                          fontSize: 12,
                        ),
                      ),
                      backgroundColor: user.isAdmin ? AppColors.primary : AppColors.navHighlight,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Mon compte',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.add_location_alt, color: AppColors.primary),
                    title: const Text('Proposer un lieu'),
                    subtitle: const Text('Soumis pour validation par l\'équipe'),
                    onTap: () => context.push('/submit-place'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.notifications, color: AppColors.primary),
                    title: const Text('Notifications'),
                    onTap: () => context.push('/notifications'),
                  ),
                  if (!user.isAdmin) ...[
                    ListTile(
                      leading: const Icon(Icons.verified_user_outlined, color: AppColors.textSecondary),
                      title: const Text('Activer l\'accès administrateur'),
                      subtitle: const Text('Réservé aux comptes autorisés'),
                      onTap: () => _claimAdmin(context, ref),
                    ),
                  ],
                  if (user.isAdmin) ...[
                    const Divider(height: 32),
                    Text(
                      'Administration',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Card(
                      color: AppColors.navHighlight,
                      child: ListTile(
                        leading: const Icon(Icons.pending_actions, color: AppColors.primary),
                        title: const Text('Demandes de lieux'),
                        subtitle: const Text('Approuver ou refuser les propositions'),
                        trailing: pendingCount > 0
                            ? CircleAvatar(
                                radius: 14,
                                backgroundColor: AppColors.primary,
                                child: Text(
                                  '$pendingCount',
                                  style: const TextStyle(color: Colors.white, fontSize: 12),
                                ),
                              )
                            : const Icon(Icons.chevron_right),
                        onTap: () => context.push(AppRoutes.adminModeration),
                      ),
                    ),
                    ListTile(
                      leading: const Icon(Icons.admin_panel_settings, color: AppColors.primary),
                      title: const Text('Tableau de bord admin'),
                      onTap: () => context.push(AppRoutes.admin),
                    ),
                    ListTile(
                      leading: const Icon(Icons.fact_check, color: AppColors.primary),
                      title: const Text('File de modération'),
                      onTap: () => context.push(AppRoutes.adminModeration),
                    ),
                  ],
                  const Divider(height: 32),
                  ListTile(
                    leading: const Icon(Icons.logout, color: AppColors.primary),
                    title: const Text('Se déconnecter'),
                    onTap: () async {
                      await ref.read(profileSetupLocalProvider.notifier).reset();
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
