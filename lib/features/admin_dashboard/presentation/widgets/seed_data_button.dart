import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';

/// Dev helper — seeds sample places via Cloud Function.
class SeedDataButton extends ConsumerWidget {
  const SeedDataButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    if (user == null || !user.isAdmin) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: OutlinedButton.icon(
        icon: const Icon(Icons.cloud_upload),
        label: const Text('Seed sample places (dev)'),
        onPressed: () async {
          try {
            final callable = FirebaseFunctions.instanceFor(region: 'europe-west1')
                .httpsCallable('seedSampleData');
            final result = await callable.call<Map<String, dynamic>>();
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Seeded ${result.data['count']} places')),
              );
            }
          } catch (e) {
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Seed failed: $e')),
              );
            }
          }
        },
      ),
    );
  }
}
