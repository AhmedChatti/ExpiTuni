import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:tunisia_explorer/core/constants/app_colors.dart';
import 'package:tunisia_explorer/core/constants/app_sizes.dart';
import 'package:tunisia_explorer/core/constants/category_catalog.dart';
import 'package:tunisia_explorer/core/data/repositories.dart';
import 'package:tunisia_explorer/core/models/app_models.dart';
import 'package:tunisia_explorer/core/utils/app_feedback.dart';
import 'package:tunisia_explorer/core/widgets/expituni_header.dart';

/// Glovo-style category results — sub-themes, city filters, place list.
class CategoryBrowseScreen extends ConsumerStatefulWidget {
  const CategoryBrowseScreen({required this.categoryId, super.key});

  final String categoryId;

  @override
  ConsumerState<CategoryBrowseScreen> createState() => _CategoryBrowseScreenState();
}

class _CategoryBrowseScreenState extends ConsumerState<CategoryBrowseScreen> {
  String? _selectedThemeId;
  String? _selectedCity;
  final _searchController = TextEditingController();
  List<Place> _places = [];
  bool _loading = true;

  MainCategory get _category =>
      CategoryCatalog.byId(widget.categoryId) ?? CategoryCatalog.all.first;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPlaces() async {
    setState(() => _loading = true);
    final allPlaces = <Place>[];
    for (final cat in _category.placeCategories) {
      final result = await ref.read(placesRepositoryProvider).search(
            SearchFilters(category: cat, sortBy: SearchSort.rating),
            limit: 50,
          );
      result.when(
        success: (list) => allPlaces.addAll(list),
        onFailure: (_) {},
      );
    }
    if (mounted) {
      setState(() {
        _places = allPlaces;
        _loading = false;
      });
    }
  }

  List<Place> get _filtered {
    var list = _places;
    if (_selectedCity != null) {
      list = list.where((p) => p.city.toLowerCase().contains(_selectedCity!.toLowerCase())).toList();
    }
    if (_selectedThemeId != null) {
      final theme = _category.subThemes.firstWhere((t) => t.id == _selectedThemeId);
      if (theme.keyword != null) {
        final kw = theme.keyword!.toLowerCase();
        list = list.where((p) {
          final name = p.name.fr.toLowerCase();
          final desc = p.description.fr.toLowerCase();
          return name.contains(kw) || desc.contains(kw) || p.category.firestoreValue.contains(kw);
        }).toList();
      }
    }
    final q = _searchController.text.trim().toLowerCase();
    if (q.isNotEmpty) {
      list = list.where((p) => p.name.fr.toLowerCase().contains(q) || p.city.toLowerCase().contains(q)).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final category = _category;
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ExpituniHeader(
              showBack: true,
              onBack: () => context.pop(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
              child: Text(
                category.labelFr,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.md),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Rechercher dans ${category.labelFr}',
                  prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                  filled: true,
                  fillColor: AppColors.surfaceCard,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(28),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
                itemCount: category.subThemes.length,
                itemBuilder: (_, i) {
                  final theme = category.subThemes[i];
                  final selected = _selectedThemeId == theme.id;
                  return Padding(
                    padding: const EdgeInsets.only(right: 16),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedThemeId = selected ? null : theme.id;
                        });
                        AppFeedback.snack(
                          context,
                          selected ? 'Filtre retiré' : 'Filtre : ${theme.labelFr}',
                        );
                      },
                      child: Column(
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected ? AppColors.primary : AppColors.surfaceCard,
                              border: Border.all(
                                color: AppColors.primary.withValues(alpha: 0.2),
                              ),
                            ),
                            child: Icon(
                              theme.icon,
                              color: selected ? Colors.white : AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            width: 72,
                            child: Text(
                              theme.labelFr,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.md),
                children: [
                  _CityChip(
                    label: 'Toutes les villes',
                    selected: _selectedCity == null,
                    onTap: () => setState(() => _selectedCity = null),
                  ),
                  ...category.cityFilters.map(
                    (city) => _CityChip(
                      label: city,
                      selected: _selectedCity == city,
                      onTap: () {
                        setState(() => _selectedCity = city);
                        AppFeedback.snack(context, 'Ville : $city');
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : filtered.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search_off, size: 48, color: AppColors.textSecondary),
                              const SizedBox(height: 12),
                              const Text('Aucun lieu trouvé'),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedCity = null;
                                    _selectedThemeId = null;
                                    _searchController.clear();
                                  });
                                },
                                child: const Text('Réinitialiser les filtres'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(AppSizes.md),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final p = filtered[i];
                            return _PlaceListTile(
                              place: p,
                              onTap: () => context.push('/place/${p.id}'),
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

class _CityChip extends StatelessWidget {
  const _CityChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.navHighlight,
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: selected ? AppColors.primary : AppColors.textPrimary,
          fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
    );
  }
}

class _PlaceListTile extends StatelessWidget {
  const _PlaceListTile({required this.place, required this.onTap});

  final Place place;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: AppColors.surfaceCard,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryVariant],
                  ),
                ),
                child: Center(
                  child: Text(
                    place.name.fr.isNotEmpty ? place.name.fr[0] : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      place.name.fr.isNotEmpty ? place.name.fr : place.name.en,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    Text(
                      '${place.city} · ${place.category.firestoreValue}',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: AppColors.accentGold, size: 16),
                        Text(' ${place.ratingAverage.toStringAsFixed(1)}'),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
