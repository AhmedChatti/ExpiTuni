import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:tunisia_explorer/core/constants/app_sizes.dart';
import 'package:tunisia_explorer/core/data/repositories.dart';
import 'package:tunisia_explorer/core/models/app_models.dart';
import 'package:tunisia_explorer/core/providers/app_providers.dart';
import 'package:tunisia_explorer/features/auth/presentation/providers/auth_providers.dart';
import 'package:tunisia_explorer/features/auth/domain/entities/app_user.dart';
import 'package:tunisia_explorer/core/widgets/back_leading.dart';
import 'package:tunisia_explorer/core/widgets/premium_paywall_sheet.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';

/// Full place detail with parallax header, reviews, and actions.
class PlaceDetailScreen extends ConsumerStatefulWidget {
  const PlaceDetailScreen({required this.placeId, super.key});
  final String placeId;

  @override
  ConsumerState<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends ConsumerState<PlaceDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(placesRepositoryProvider).incrementViewCount(widget.placeId),
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final placeAsync = ref.watch(placeDetailProvider(widget.placeId));
    final isPremium = ref.watch(isPremiumProvider).valueOrNull ?? false;
    final premiumAsync = ref.watch(premiumDetailsProvider(widget.placeId));
    final favorites = ref.watch(favoriteIdsProvider).valueOrNull ?? [];
    final user = ref.watch(authStateProvider).valueOrNull;

    return placeAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (_, __) => Scaffold(
        appBar: AppBar(leading: const BackLeading()),
        body: const Center(child: Text('Erreur')),
      ),
      data: (place) {
        if (place == null) {
          return Scaffold(
            appBar: AppBar(leading: const BackLeading()),
            body: const Center(child: Text('Lieu introuvable')),
          );
        }
        final blurred = place.isHiddenGem && !isPremium;
        final name = blurred ? place.teaserName(locale) : place.localizedName(locale);
        final description = blurred
            ? 'Les membres Premium débloquent l\'histoire complète et l\'emplacement exact.'
            : (premiumAsync.valueOrNull?.fullDescription.forLocale(locale) ??
                place.localizedDescription(locale));

        return Scaffold(
          body: CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 260,
                pinned: true,
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new),
                  onPressed: () => context.pop(),
                ),
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Theme.of(context).colorScheme.primary,
                          Theme.of(context).colorScheme.secondary,
                        ],
                      ),
                    ),
                    child: blurred
                        ? const Center(child: Icon(Icons.lock, size: 48, color: Colors.white70))
                        : null,
                  ),
                ),
                actions: [
                  IconButton(
                    icon: Icon(
                      favorites.contains(place.id) ? Icons.favorite : Icons.favorite_border,
                    ),
                    onPressed: user == null
                        ? () {
                            AppFeedback.snack(context, 'Connectez-vous pour enregistrer vos favoris');
                            context.push('/sign-in');
                          }
                        : () async {
                            final wasFavorite = favorites.contains(place.id);
                            await ref
                                .read(favoritesRepositoryProvider)
                                .toggleFavorite(user.uid, place.id);
                            if (!context.mounted) return;
                            AppFeedback.snack(
                              context,
                              wasFavorite ? 'Retiré des favoris' : 'Ajouté aux favoris ❤️',
                            );
                          },
                  ),
                  IconButton(
                    icon: const Icon(Icons.share),
                    onPressed: () async {
                      await Share.share('Découvrez $name à ${place.city} sur ExpiTuni !');
                      if (context.mounted) {
                        AppFeedback.snack(context, 'Merci pour le partage !');
                      }
                    },
                  ),
                ],
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(AppSizes.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Chip(label: Text(place.category.firestoreValue)),
                          const SizedBox(width: AppSizes.sm),
                          Text('${place.city}, ${place.governorate}'),
                        ],
                      ),
                      const SizedBox(height: AppSizes.sm),
                      Row(
                        children: [
                          RatingBarIndicator(
                            rating: place.ratingAverage,
                            itemBuilder: (_, __) => const Icon(Icons.star, color: Colors.amber),
                            itemCount: 5,
                            itemSize: 20,
                          ),
                          const SizedBox(width: AppSizes.sm),
                          Text('${place.ratingAverage.toStringAsFixed(1)} (${place.ratingCount})'),
                        ],
                      ),
                      const SizedBox(height: AppSizes.md),
                      Text(description, style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: AppSizes.lg),
                      if (!blurred && (place.geo != null || premiumAsync.valueOrNull?.geo != null))
                        OutlinedButton.icon(
                          onPressed: () async {
                            await _openMaps(
                              premiumAsync.valueOrNull?.geo ?? place.geo!,
                            );
                            if (context.mounted) {
                              AppFeedback.snack(context, 'Ouverture de l\'itinéraire…');
                            }
                          },
                          icon: const Icon(Icons.directions),
                          label: const Text('Itinéraire'),
                        ),
                      if (blurred)
                        FilledButton(
                          onPressed: () => showModalBottomSheet<void>(
                            context: context,
                            builder: (_) => const PremiumPaywallSheet(),
                          ),
                          child: const Text('Débloquer les trésors cachés'),
                        ),
                      const SizedBox(height: AppSizes.lg),
                      _InfoSection(place: place),
                      const SizedBox(height: AppSizes.lg),
                      Text('Avis', style: Theme.of(context).textTheme.titleLarge),
                      _CommentsSection(placeId: place.id),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openMaps(dynamic geo) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${geo.latitude},${geo.longitude}',
    );
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class _InfoSection extends StatelessWidget {
  const _InfoSection({required this.place});
  final dynamic place;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (place.phone != null) ListTile(leading: const Icon(Icons.phone), title: Text(place.phone)),
        if (place.website != null) ListTile(leading: const Icon(Icons.language), title: Text(place.website)),
        ListTile(
          leading: const Icon(Icons.payments),
          title: Text(place.entranceIsFree ? 'Entrée gratuite' : '${place.entranceFeeAmount} ${place.entranceFeeCurrency}'),
        ),
        if (place.hasParking) const ListTile(leading: Icon(Icons.local_parking), title: Text('Parking disponible')),
        if (place.familyFriendly) const ListTile(leading: Icon(Icons.family_restroom), title: Text('Adapté aux familles')),
        if (place.isTemporarilyClosed)
          const ListTile(leading: Icon(Icons.warning), title: Text('Fermé temporairement')),
      ],
    );
  }
}

class _CommentsSection extends ConsumerStatefulWidget {
  const _CommentsSection({required this.placeId});
  final String placeId;

  @override
  ConsumerState<_CommentsSection> createState() => _CommentsSectionState();
}

class _CommentsSectionState extends ConsumerState<_CommentsSection> {
  final _controller = TextEditingController();
  double _rating = 5;
  bool _submitting = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submitReview(AppUser user) async {
    if (_controller.text.trim().isEmpty) {
      AppFeedback.snack(context, 'Écrivez quelques mots sur votre visite', isError: true);
      return;
    }
    setState(() => _submitting = true);
    final result = await ref.read(commentsRepositoryProvider).addComment(
          placeId: widget.placeId,
          userId: user.uid,
          userDisplayName: user.displayName,
          userPhotoUrl: user.photoUrl,
          text: _controller.text.trim(),
          rating: _rating.round(),
        );
    if (!mounted) return;
    setState(() => _submitting = false);
    result.when(
      success: (_) async {
        _controller.clear();
        await AppFeedback.thankYouDialog(
          context,
          title: 'Merci pour votre avis !',
          message: 'Votre note de $_rating étoile(s) aide les autres voyageurs.',
        );
      },
      onFailure: (f) => AppFeedback.snack(context, f.message, isError: true),
    );
  }

  void _onStarRating(double rating) {
    setState(() => _rating = rating);
    AppFeedback.snack(
      context,
      'Vous avez noté ${rating.round()} étoile${rating.round() > 1 ? 's' : ''} — merci !',
    );
  }

  @override
  Widget build(BuildContext context) {
    final comments = ref.watch(commentsProvider(widget.placeId));
    final user = ref.watch(authStateProvider).valueOrNull;

    return Column(
      children: [
        if (user != null) ...[
          TextField(controller: _controller, decoration: const InputDecoration(hintText: 'Écrire un avis')),
          RatingBar.builder(
            initialRating: _rating,
            minRating: 1,
            itemBuilder: (_, __) => const Icon(Icons.star, color: Colors.amber),
            onRatingUpdate: _onStarRating,
          ),
          const SizedBox(height: 8),
          FilledButton.icon(
            onPressed: _submitting ? null : () => _submitReview(user),
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.send),
            label: Text(_submitting ? 'Envoi…' : 'Publier l\'avis'),
          ),
        ],
        comments.when(
          loading: () => const CircularProgressIndicator(),
          error: (_, __) => const Text('Impossible de charger les avis'),
          data: (list) => Column(
            children: list
                .map(
                  (c) => ListTile(
                    title: Text(c.userDisplayName),
                    subtitle: Text(c.text),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('${c.rating}★'),
                        IconButton(
                          icon: const Icon(Icons.flag_outlined),
                          onPressed: user == null
                              ? null
                              : () async {
                                  await ref.read(commentsRepositoryProvider).reportComment(
                                        c.id,
                                        user.uid,
                                        'inappropriate',
                                      );
                                  if (context.mounted) {
                                    AppFeedback.snack(context, 'Signalement envoyé. Merci.');
                                  }
                                },
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}
