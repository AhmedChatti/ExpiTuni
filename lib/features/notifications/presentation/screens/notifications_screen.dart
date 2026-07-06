import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/data/repositories.dart';
import 'package:tunisia_explorer/core/providers/app_providers.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';
import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';

/// Boîte de réception des notifications.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    final user = ref.watch(authStateProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          children: [
            ExpituniHeader(
              showBack: true,
              onBack: () => context.pop(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Notifications',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ),
            Expanded(
              child: notifications.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                error: (_, __) => const Center(child: Text('Connectez-vous pour voir les notifications')),
                data: (items) {
                  if (items.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.notifications_none, size: 64, color: AppColors.textSecondary),
                          const SizedBox(height: 16),
                          const Text('Aucune notification pour le moment'),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: () => AppFeedback.snack(
                              context,
                              'Nous vous préviendrons dès qu\'il y aura du nouveau !',
                            ),
                            child: const Text('Compris'),
                          ),
                        ],
                      ),
                    );
                  }
                  return ListView.builder(
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final n = items[i];
                      return ListTile(
                        leading: Icon(n.isRead ? Icons.mark_email_read : Icons.mark_email_unread),
                        title: Text(n.title),
                        subtitle: Text(n.body),
                        onTap: user == null
                            ? null
                            : () async {
                                if (!n.isRead) {
                                  await ref
                                      .read(notificationsRepositoryProvider)
                                      .markAsRead(user.uid, n.id);
                                }
                                if (context.mounted) {
                                  AppFeedback.snack(context, 'Notification ouverte');
                                }
                              },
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
