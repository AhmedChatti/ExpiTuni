import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tunisia_explorer/core/constants/app_sizes.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/models/app_models.dart';
import 'package:tunisia_explorer/core/providers/app_providers.dart';

/// Search screen with composable filters.
class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filters = ref.watch(searchFiltersProvider);
    final results = ref.watch(searchResultsProvider);
    final locale = Localizations.localeOf(context).languageCode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search'),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(AppSizes.sm),
            child: Row(
              children: [
                _FilterChip(
                  label: 'Tunis',
                  selected: filters.city == 'Tunis',
                  onSelected: (v) {
                    ref.read(searchFiltersProvider.notifier).state =
                        filters.copyWith(city: v ? 'Tunis' : null);
                    AppFeedback.snack(context, v ? 'Filtering by Tunis' : 'City filter cleared');
                  },
                ),
                _FilterChip(
                  label: 'Sousse',
                  selected: filters.city == 'Sousse',
                  onSelected: (v) => ref.read(searchFiltersProvider.notifier).state =
                      filters.copyWith(city: v ? 'Sousse' : null),
                ),
                _FilterChip(
                  label: 'Beach',
                  selected: filters.category == PlaceCategory.beach,
                  onSelected: (v) => ref.read(searchFiltersProvider.notifier).state =
                      filters.copyWith(category: v ? PlaceCategory.beach : null),
                ),
                _FilterChip(
                  label: 'Restaurant',
                  selected: filters.category == PlaceCategory.restaurant,
                  onSelected: (v) => ref.read(searchFiltersProvider.notifier).state =
                      filters.copyWith(category: v ? PlaceCategory.restaurant : null),
                ),
                _FilterChip(
                  label: 'Family',
                  selected: filters.familyFriendly == true,
                  onSelected: (v) => ref.read(searchFiltersProvider.notifier).state =
                      filters.copyWith(familyFriendly: v ? true : null),
                ),
                _FilterChip(
                  label: 'Free',
                  selected: filters.freeOnly == true,
                  onSelected: (v) => ref.read(searchFiltersProvider.notifier).state =
                      filters.copyWith(freeOnly: v ? true : null),
                ),
              ],
            ),
          ),
          Expanded(
            child: results.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (_, __) => const Center(child: Text('Search failed')),
              data: (places) => ListView.builder(
                itemCount: places.length,
                itemBuilder: (_, i) {
                  final p = places[i];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      child: Text(p.localizedName(locale)[0]),
                    ),
                    title: Text(p.localizedName(locale)),
                    subtitle: Text('${p.city} · ${p.category.firestoreValue}'),
                    trailing: Text('${p.ratingAverage.toStringAsFixed(1)} ★'),
                    onTap: () => context.push('/place/${p.id}'),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSizes.sm),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: onSelected,
      ),
    );
  }
}
