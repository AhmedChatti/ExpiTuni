import 'package:cloud_firestore/cloud_firestore.dart';

/// Localized content stored as {ar, fr, en} maps in Firestore.
class LocalizedText {
  const LocalizedText({required this.ar, required this.fr, required this.en});

  final String ar;
  final String fr;
  final String en;

  factory LocalizedText.fromMap(Map<String, dynamic>? map) {
    if (map == null) return const LocalizedText(ar: '', fr: '', en: '');
    return LocalizedText(
      ar: map['ar'] as String? ?? '',
      fr: map['fr'] as String? ?? '',
      en: map['en'] as String? ?? '',
    );
  }

  Map<String, String> toMap() => {'ar': ar, 'fr': fr, 'en': en};

  String forLocale(String languageCode) => switch (languageCode) {
        'ar' => ar.isNotEmpty ? ar : en,
        'fr' => fr.isNotEmpty ? fr : en,
        _ => en.isNotEmpty ? en : fr,
      };
}

/// Place categories supported by the app.
enum PlaceCategory {
  restaurant,
  cafe,
  hotel,
  beach,
  museum,
  hiking,
  tyrolienne,
  skydiving,
  snorkeling,
  quadTour,
  festival,
  nightlife,
  hiddenGem,
}

extension PlaceCategoryX on PlaceCategory {
  String get firestoreValue => switch (this) {
        PlaceCategory.restaurant => 'restaurant',
        PlaceCategory.cafe => 'cafe',
        PlaceCategory.hotel => 'hotel',
        PlaceCategory.beach => 'beach',
        PlaceCategory.museum => 'museum',
        PlaceCategory.hiking => 'hiking',
        PlaceCategory.tyrolienne => 'tyrolienne',
        PlaceCategory.skydiving => 'skydiving',
        PlaceCategory.snorkeling => 'snorkeling',
        PlaceCategory.quadTour => 'quad_tour',
        PlaceCategory.festival => 'festival',
        PlaceCategory.nightlife => 'nightlife',
        PlaceCategory.hiddenGem => 'hidden_gem',
      };

  static PlaceCategory fromString(String? value) => PlaceCategory.values.firstWhere(
        (c) => c.firestoreValue == value,
        orElse: () => PlaceCategory.restaurant,
      );
}

enum PlaceStatus { approved, pending, rejected }

extension PlaceStatusX on PlaceStatus {
  String get firestoreValue => name;
  static PlaceStatus fromString(String? value) =>
      PlaceStatus.values.firstWhere((s) => s.name == value, orElse: () => PlaceStatus.pending);
}

/// Domain entity for a discoverable place.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.city,
    required this.governorate,
    this.geo,
    this.photos = const [],
    this.isHiddenGem = false,
    this.isFeatured = false,
    this.status = PlaceStatus.approved,
    this.ratingAverage = 0,
    this.ratingCount = 0,
    this.popularityScore = 0,
    this.familyFriendly = false,
    this.petsAllowed = false,
    this.isTemporarilyClosed = false,
    this.openingHours = const {},
    this.entranceFeeAmount,
    this.entranceFeeCurrency = 'TND',
    this.entranceIsFree = true,
    this.phone,
    this.website,
    this.amenities = const [],
    this.hasParking = false,
    this.bestSeason = const [],
    this.createdAt,
  });

  final String id;
  final LocalizedText name;
  final LocalizedText description;
  final PlaceCategory category;
  final String city;
  final String governorate;
  final GeoPoint? geo;
  final List<String> photos;
  final bool isHiddenGem;
  final bool isFeatured;
  final PlaceStatus status;
  final double ratingAverage;
  final int ratingCount;
  final double popularityScore;
  final bool familyFriendly;
  final bool petsAllowed;
  final bool isTemporarilyClosed;
  final Map<String, dynamic> openingHours;
  final double? entranceFeeAmount;
  final String entranceFeeCurrency;
  final bool entranceIsFree;
  final String? phone;
  final String? website;
  final List<String> amenities;
  final bool hasParking;
  final List<String> bestSeason;
  final DateTime? createdAt;

  String localizedName(String locale) => name.forLocale(locale);
  String localizedDescription(String locale) => description.forLocale(locale);

  /// Teaser name for hidden gems (non-premium users).
  String teaserName(String locale) {
    final full = localizedName(locale);
    if (full.isEmpty) return '•••';
    return '${full[0]}•••';
  }
}

/// Premium-only place details stored in subcollection.
class PlacePremiumDetails {
  const PlacePremiumDetails({
    required this.fullDescription,
    required this.geo,
    required this.photos,
  });

  final LocalizedText fullDescription;
  final GeoPoint geo;
  final List<String> photos;
}

/// App event tied to a place or city.
class AppEvent {
  const AppEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.city,
    required this.date,
    this.placeId,
    this.coverImage,
  });

  final String id;
  final String title;
  final String description;
  final String city;
  final DateTime date;
  final String? placeId;
  final String? coverImage;
}

/// User-submitted place or edit suggestion.
class Submission {
  const Submission({
    required this.id,
    required this.type,
    required this.proposedData,
    required this.submittedBy,
    required this.status,
    required this.createdAt,
    this.targetPlaceId,
    this.reviewNotes,
  });

  final String id;
  final String type;
  final Map<String, dynamic> proposedData;
  final String submittedBy;
  final String status;
  final DateTime createdAt;
  final String? targetPlaceId;
  final String? reviewNotes;
}

/// Place comment / review.
class PlaceComment {
  const PlaceComment({
    required this.id,
    required this.userId,
    required this.userDisplayName,
    required this.text,
    required this.rating,
    required this.createdAt,
    this.userPhotoUrl,
    this.photos = const [],
    this.likesCount = 0,
    this.status = 'visible',
  });

  final String id;
  final String userId;
  final String userDisplayName;
  final String? userPhotoUrl;
  final String text;
  final int rating;
  final List<String> photos;
  final int likesCount;
  final String status;
  final DateTime createdAt;
}

/// In-app notification item.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.relatedPlaceId,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String body;
  final String type;
  final String? relatedPlaceId;
  final bool isRead;
  final DateTime createdAt;
}

/// Composable search filters driving Firestore queries.
class SearchFilters {
  const SearchFilters({
    this.city,
    this.governorate,
    this.category,
    this.minRating,
    this.familyFriendly,
    this.freeOnly,
    this.sortBy = SearchSort.trending,
  });

  final String? city;
  final String? governorate;
  final PlaceCategory? category;
  final double? minRating;
  final bool? familyFriendly;
  final bool? freeOnly;
  final SearchSort sortBy;

  SearchFilters copyWith({
    String? city,
    String? governorate,
    PlaceCategory? category,
    double? minRating,
    bool? familyFriendly,
    bool? freeOnly,
    SearchSort? sortBy,
  }) {
    return SearchFilters(
      city: city ?? this.city,
      governorate: governorate ?? this.governorate,
      category: category ?? this.category,
      minRating: minRating ?? this.minRating,
      familyFriendly: familyFriendly ?? this.familyFriendly,
      freeOnly: freeOnly ?? this.freeOnly,
      sortBy: sortBy ?? this.sortBy,
    );
  }
}

enum SearchSort { trending, rating, newest, distance }

/// Firestore ↔ entity mapping helpers.
abstract final class PlaceMapper {
  static Place fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return Place(
      id: doc.id,
      name: LocalizedText.fromMap(data['name'] as Map<String, dynamic>?),
      description: LocalizedText.fromMap(data['description'] as Map<String, dynamic>?),
      category: PlaceCategoryX.fromString(data['category'] as String?),
      city: data['city'] as String? ?? '',
      governorate: data['governorate'] as String? ?? '',
      geo: data['geo'] as GeoPoint?,
      photos: List<String>.from(data['photos'] as List? ?? []),
      isHiddenGem: data['isHiddenGem'] as bool? ?? false,
      isFeatured: data['isFeatured'] as bool? ?? false,
      status: PlaceStatusX.fromString(data['status'] as String?),
      ratingAverage: (data['ratingAverage'] as num?)?.toDouble() ?? 0,
      ratingCount: data['ratingCount'] as int? ?? 0,
      popularityScore: (data['popularityScore'] as num?)?.toDouble() ?? 0,
      familyFriendly: data['familyFriendly'] as bool? ?? false,
      petsAllowed: data['petsAllowed'] as bool? ?? false,
      isTemporarilyClosed: data['isTemporarilyClosed'] as bool? ?? false,
      openingHours: Map<String, dynamic>.from(data['openingHours'] as Map? ?? {}),
      entranceFeeAmount: (data['entranceFee']?['amount'] as num?)?.toDouble(),
      entranceFeeCurrency: data['entranceFee']?['currency'] as String? ?? 'TND',
      entranceIsFree: data['entranceFee']?['isFree'] as bool? ?? true,
      phone: data['phone'] as String?,
      website: data['website'] as String?,
      amenities: List<String>.from(data['amenities'] as List? ?? []),
      hasParking: data['hasParking'] as bool? ?? false,
      bestSeason: List<String>.from(data['bestSeason'] as List? ?? []),
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  static Map<String, dynamic> toFirestoreMap(Place place) => {
        'name': place.name.toMap(),
        'description': place.description.toMap(),
        'category': place.category.firestoreValue,
        'city': place.city,
        'governorate': place.governorate,
        if (place.geo != null) 'geo': place.geo,
        'photos': place.photos,
        'isHiddenGem': place.isHiddenGem,
        'isFeatured': place.isFeatured,
        'status': place.status.firestoreValue,
        'ratingAverage': place.ratingAverage,
        'ratingCount': place.ratingCount,
        'popularityScore': place.popularityScore,
        'familyFriendly': place.familyFriendly,
        'petsAllowed': place.petsAllowed,
        'isTemporarilyClosed': place.isTemporarilyClosed,
        'openingHours': place.openingHours,
        'entranceFee': {
          'amount': place.entranceFeeAmount,
          'currency': place.entranceFeeCurrency,
          'isFree': place.entranceIsFree,
        },
        'phone': place.phone,
        'website': place.website,
        'amenities': place.amenities,
        'hasParking': place.hasParking,
        'bestSeason': place.bestSeason,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
