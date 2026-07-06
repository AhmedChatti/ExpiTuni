import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tunisia_explorer/core/constants/app_sizes.dart';
import 'package:tunisia_explorer/core/data/repositories.dart';
import 'package:tunisia_explorer/core/providers/app_providers.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';

/// Premium subscription paywall bottom sheet.
class PremiumPaywallSheet extends ConsumerWidget {
  const PremiumPaywallSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.lg,
        right: AppSizes.lg,
        top: AppSizes.lg,
        bottom: MediaQuery.of(context).viewInsets.bottom + AppSizes.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Trésors cachés',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: AppSizes.sm),
          const Text('Débloquez les emplacements exacts, galeries complètes et secrets locaux.'),
          const SizedBox(height: AppSizes.lg),
          FilledButton(
            onPressed: () async {
              await ref.read(subscriptionRepositoryProvider).purchaseAnnual();
              ref.invalidate(isPremiumProvider);
              if (context.mounted) {
                Navigator.pop(context);
                await AppFeedback.thankYouDialog(
                  context,
                  title: 'Bienvenue Premium !',
                  message: 'Les trésors cachés sont débloqués.',
                );
              }
            },
            child: const Text('Premium · Annuel'),
          ),
          const SizedBox(height: AppSizes.sm),
          OutlinedButton(
            onPressed: () async {
              await ref.read(subscriptionRepositoryProvider).purchaseMonthly();
              ref.invalidate(isPremiumProvider);
              if (context.mounted) {
                Navigator.pop(context);
                AppFeedback.snack(context, 'Premium activé — merci !');
              }
            },
            child: const Text('Formule mensuelle'),
          ),
          TextButton(
            onPressed: () async {
              await ref.read(subscriptionRepositoryProvider).restorePurchases();
              if (context.mounted) AppFeedback.snack(context, 'Achats restaurés');
            },
            child: const Text('Restaurer les achats'),
          ),
        ],
      ),
    );
  }
}
