/// Localized labels for home categories (fr / en / ar).
abstract final class CategoryLabels {
  static String forCategory(String id, String locale) {
    final map = _byLocale[locale] ?? _byLocale['fr']!;
    return map[id] ?? id;
  }

  static const _byLocale = {
    'fr': {
      'restaurants': 'Restaurants',
      'cafes': 'Cafés',
      'museums': 'Musées',
      'beaches': 'Plages',
      'activities': 'Activités',
      'hotels': 'Hôtels',
      'hidden_gems': 'Trésors cachés',
    },
    'en': {
      'restaurants': 'Restaurants',
      'cafes': 'Cafés',
      'museums': 'Museums',
      'beaches': 'Beaches',
      'activities': 'Activities',
      'hotels': 'Hotels',
      'hidden_gems': 'Hidden Gems',
    },
    'ar': {
      'restaurants': 'مطاعم',
      'cafes': 'مقاهي',
      'museums': 'متاحف',
      'beaches': 'شواطئ',
      'activities': 'أنشطة',
      'hotels': 'فنادق',
      'hidden_gems': 'جواهر مخفية',
    },
  };
}
