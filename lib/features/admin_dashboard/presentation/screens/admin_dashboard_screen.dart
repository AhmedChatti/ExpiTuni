import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/providers/app_providers.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';
import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';
import '../widgets/seed_data_button.dart';

/// Tableau de bord administrateur.
class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});

  void _comingSoon(BuildContext context, String feature) {
    AppFeedback.snack(context, '$feature — panneau complet bientôt disponible');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null || !user.isAdmin) {
      return Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: Column(
            children: [
              ExpituniHeader(showBack: true, onBack: () => context.pop()),
              const Expanded(
                child: Center(child: Text('Accès réservé aux administrateurs')),
              ),
            ],
          ),
        ),
      );
    }

    final pending = ref.watch(pendingSubmissionsProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ExpituniHeader(showBack: true, onBack: () => context.pop()),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Administration',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  pending.when(
                    data: (list) => Card(
                      child: ListTile(
                        leading: const Icon(Icons.pending_actions, color: AppColors.primary),
                        title: const Text('Soumissions en attente'),
                        trailing: Chip(label: Text('${list.length}')),
                        onTap: () => context.push('/admin/moderation'),
                      ),
                    ),
                    loading: () => const LinearProgressIndicator(color: AppColors.primary),
                    error: (_, __) => const ListTile(title: Text('Impossible de charger la file')),
                  ),
                  ListTile(
                    leading: const Icon(Icons.fact_check, color: AppColors.primary),
                    title: const Text('File de modération'),
                    onTap: () => context.push('/admin/moderation'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.report, color: AppColors.primary),
                    title: const Text('Signalements'),
                    subtitle: const Text('Commentaires et lieux signalés'),
                    onTap: () => _comingSoon(context, 'Signalements'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.place, color: AppColors.primary),
                    title: const Text('Gestion des lieux'),
                    subtitle: const Text('Mise en avant, horaires, fermeture temporaire'),
                    onTap: () => _comingSoon(context, 'Gestion des lieux'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.people, color: AppColors.primary),
                    title: const Text('Gestion des utilisateurs'),
                    onTap: () => _comingSoon(context, 'Gestion des utilisateurs'),
                  ),
                  ListTile(
                    leading: const Icon(Icons.campaign, color: AppColors.primary),
                    title: const Text('Notification groupée'),
                    onTap: () => AppFeedback.confirm(
                      context,
                      title: 'Envoyer une notification ?',
                      message: 'Tous les utilisateurs seront notifiés (démo).',
                      onConfirm: () => AppFeedback.snack(context, 'Notification groupée en file (démo)'),
                    ),
                  ),
                  const SeedDataButton(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
