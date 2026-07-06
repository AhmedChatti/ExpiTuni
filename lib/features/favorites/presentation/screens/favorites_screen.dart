import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/data/repositories.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/providers/app_providers.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';
import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';

/// Liste des favoris de l'utilisateur.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authStateProvider).valueOrNull;
    final locale = Localizations.localeOf(context).languageCode;
    final favoriteIds = ref.watch(favoriteIdsProvider);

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
                      const Text('Connectez-vous pour enregistrer vos favoris'),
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const ExpituniHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Mes favoris',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            Expanded(
              child: favoriteIds.when(
                loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                error: (_, __) => const Center(child: Text('Erreur lors du chargement')),
                data: (ids) {
                  if (ids.isEmpty) {
                    return const Center(child: Text('Aucun favori pour le moment'));
                  }
                  return ListView.builder(
                    itemCount: ids.length,
                    itemBuilder: (_, i) => _FavoriteTile(placeId: ids[i], locale: locale, userId: user.uid),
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

class _FavoriteTile extends ConsumerWidget {
  const _FavoriteTile({
    required this.placeId,
    required this.locale,
    required this.userId,
  });

  final String placeId;
  final String locale;
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placeAsync = ref.watch(placeDetailProvider(placeId));
    return placeAsync.when(
      loading: () => const ListTile(title: Text('Chargement…')),
      error: (_, __) => const ListTile(title: Text('Erreur')),
      data: (place) {
        if (place == null) return const SizedBox.shrink();
        return ListTile(
          title: Text(place.localizedName(locale)),
          subtitle: Text(place.city),
          trailing: IconButton(
            icon: const Icon(Icons.favorite, color: Colors.red),
            onPressed: () async {
              await ref.read(favoritesRepositoryProvider).toggleFavorite(userId, placeId);
              if (context.mounted) {
                AppFeedback.snack(context, 'Retiré des favoris');
              }
            },
          ),
          onTap: () => context.push('/place/$placeId'),
        );
      },
    );
  }
}
