import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/data/repositories.dart';
import 'package:tunisia_explorer/core/providers/app_providers.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';
import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';

/// File de modération pour les soumissions en attente.
class ModerationScreen extends ConsumerWidget {
  const ModerationScreen({super.key});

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

    final submissions = ref.watch(pendingSubmissionsProvider);

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ExpituniHeader(showBack: true, onBack: () => context.pop()),
            Expanded(
              child: submissions.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                error: (_, __) => const Center(child: Text('Accès refusé ou erreur')),
                data: (list) {
                  if (list.isEmpty) {
                    return const Center(child: Text('Aucune soumission en attente — tout est à jour !'));
                  }
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (_, i) {
                      final s = list[i];
                      final name = s.proposedData['name']?['fr'] ??
                          s.proposedData['name']?['en'] ??
                          'Sans titre';
                      return Card(
                        margin: const EdgeInsets.all(12),
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$name (${s.type})', style: Theme.of(context).textTheme.titleMedium),
                              Text('Ville : ${s.proposedData['city'] ?? ''}'),
                              Text('Par : ${s.submittedBy}'),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  FilledButton(
                                    style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                                    onPressed: user == null
                                        ? null
                                        : () async {
                                            await ref
                                                .read(submissionsRepositoryProvider)
                                                .approveSubmission(s.id, user.uid);
                                            if (context.mounted) {
                                              await AppFeedback.thankYouDialog(
                                                context,
                                                title: 'Approuvé !',
                                                message: '$name est maintenant visible pour les voyageurs.',
                                              );
                                            }
                                          },
                                    child: const Text('Approuver'),
                                  ),
                                  const SizedBox(width: 8),
                                  OutlinedButton(
                                    onPressed: user == null
                                        ? null
                                        : () async {
                                            await ref.read(submissionsRepositoryProvider).rejectSubmission(
                                                  s.id,
                                                  user.uid,
                                                  'Ne respecte pas les règles',
                                                );
                                            if (context.mounted) {
                                              AppFeedback.snack(context, 'Soumission refusée');
                                            }
                                          },
                                    child: const Text('Refuser'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
