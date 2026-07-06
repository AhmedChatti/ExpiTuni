import 'package:flutter/material.dart';

import '../models/app_models.dart';

/// Sub-theme chip for category browse (Glovo-style horizontal menu).
class SubTheme {
  const SubTheme({
    required this.id,
    required this.labelFr,
    required this.icon,
    this.keyword,
  });

  final String id;
  final String labelFr;
  final IconData icon;
  final String? keyword;
}

/// Main discovery category shown on the home grid.
class MainCategory {
  const MainCategory({
    required this.id,
    required this.labelFr,
    required this.icon,
    required this.placeCategories,
    required this.subThemes,
    this.cityFilters = const ['Tunis', 'Sousse', 'Hammamet', 'Djerba', 'Sfax'],
  });

  final String id;
  final String labelFr;
  final IconData icon;
  final List<PlaceCategory> placeCategories;
  final List<SubTheme> subThemes;
  final List<String> cityFilters;
}

/// Catalog of home categories and browse sub-filters.
abstract final class CategoryCatalog {
  static const all = [
    MainCategory(
      id: 'restaurants',
      labelFr: 'Restaurants',
      icon: Icons.restaurant,
      placeCategories: [PlaceCategory.restaurant],
      subThemes: [
        SubTheme(id: 'pizza', labelFr: 'Pizza', icon: Icons.local_pizza, keyword: 'pizza'),
        SubTheme(id: 'sandwich', labelFr: 'Sandwichs', icon: Icons.lunch_dining, keyword: 'sandwich'),
        SubTheme(id: 'burger', labelFr: 'Burgers', icon: Icons.fastfood, keyword: 'burger'),
        SubTheme(id: 'tunisien', labelFr: 'Tunisien', icon: Icons.ramen_dining, keyword: 'tunis'),
        SubTheme(id: 'fruits_mer', labelFr: 'Fruits de mer', icon: Icons.set_meal, keyword: 'mer'),
      ],
    ),
    MainCategory(
      id: 'cafes',
      labelFr: 'Cafés',
      icon: Icons.local_cafe,
      placeCategories: [PlaceCategory.cafe],
      subThemes: [
        SubTheme(id: 'terrasse', labelFr: 'Terrasse', icon: Icons.deck, keyword: 'terrasse'),
        SubTheme(id: 'patisserie', labelFr: 'Pâtisserie', icon: Icons.cake, keyword: 'gâteau'),
        SubTheme(id: 'the', labelFr: 'Salon de thé', icon: Icons.emoji_food_beverage),
      ],
    ),
    MainCategory(
      id: 'museums',
      labelFr: 'Musées',
      icon: Icons.museum,
      placeCategories: [PlaceCategory.museum],
      subThemes: [
        SubTheme(id: 'histoire', labelFr: 'Histoire', icon: Icons.account_balance),
        SubTheme(id: 'art', labelFr: 'Art', icon: Icons.palette),
        SubTheme(id: 'archeologie', labelFr: 'Archéologie', icon: Icons.temple_buddhist),
      ],
    ),
    MainCategory(
      id: 'beaches',
      labelFr: 'Plages',
      icon: Icons.beach_access,
      placeCategories: [PlaceCategory.beach],
      subThemes: [
        SubTheme(id: 'famille', labelFr: 'Famille', icon: Icons.family_restroom),
        SubTheme(id: 'calme', labelFr: 'Calme', icon: Icons.waves),
        SubTheme(id: 'sport', labelFr: 'Sports nautiques', icon: Icons.surfing),
      ],
    ),
    MainCategory(
      id: 'activities',
      labelFr: 'Activités',
      icon: Icons.hiking,
      placeCategories: [
        PlaceCategory.hiking,
        PlaceCategory.tyrolienne,
        PlaceCategory.snorkeling,
        PlaceCategory.quadTour,
        PlaceCategory.skydiving,
      ],
      subThemes: [
        SubTheme(id: 'tyrolienne', labelFr: 'Tyrolienne', icon: Icons.cable, keyword: 'tyrolienne'),
        SubTheme(id: 'snorkeling', labelFr: 'Snorkeling', icon: Icons.scuba_diving, keyword: 'snorkel'),
        SubTheme(id: 'camel', labelFr: 'Balade à dos de chameau', icon: Icons.pets, keyword: 'chameau'),
        SubTheme(id: 'explore', labelFr: 'Exploration', icon: Icons.explore, keyword: 'explor'),
        SubTheme(id: 'quad', labelFr: 'Quad', icon: Icons.two_wheeler, keyword: 'quad'),
      ],
    ),
    MainCategory(
      id: 'hotels',
      labelFr: 'Hôtels',
      icon: Icons.hotel,
      placeCategories: [PlaceCategory.hotel],
      subThemes: [
        SubTheme(id: 'luxe', labelFr: 'Luxe', icon: Icons.star),
        SubTheme(id: 'spa', labelFr: 'Spa', icon: Icons.spa),
        SubTheme(id: 'vue_mer', labelFr: 'Vue mer', icon: Icons.water),
      ],
    ),
    MainCategory(
      id: 'hidden_gems',
      labelFr: 'Trésors cachés',
      icon: Icons.diamond_outlined,
      placeCategories: [PlaceCategory.hiddenGem],
      subThemes: [
        SubTheme(id: 'secret', labelFr: 'Lieux secrets', icon: Icons.lock_open),
        SubTheme(id: 'local', labelFr: 'Coups de cœur locaux', icon: Icons.favorite),
      ],
    ),
  ];

  static MainCategory? byId(String id) {
    try {
      return all.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }
}
