import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/repositories.dart';
import '../models/app_models.dart';
import '../../features/auth/presentation/providers/auth_providers.dart';

/// Trending places for Home carousel.
final trendingPlacesProvider = FutureProvider<List<Place>>((ref) async {
  final result = await ref.watch(placesRepositoryProvider).getTrending();
  return result.when(success: (d) => d, onFailure: (_) => []);
});

final featuredPlacesProvider = FutureProvider<List<Place>>((ref) async {
  final result = await ref.watch(placesRepositoryProvider).getFeatured();
  return result.when(success: (d) => d, onFailure: (_) => []);
});

final topRatedPlacesProvider = FutureProvider<List<Place>>((ref) async {
  final result = await ref.watch(placesRepositoryProvider).getTopRated();
  return result.when(success: (d) => d, onFailure: (_) => []);
});

final newlyAddedPlacesProvider = FutureProvider<List<Place>>((ref) async {
  final result = await ref.watch(placesRepositoryProvider).getNewlyAdded();
  return result.when(success: (d) => d, onFailure: (_) => []);
});

final hiddenGemsProvider = FutureProvider<List<Place>>((ref) async {
  final result = await ref.watch(placesRepositoryProvider).getHiddenGems();
  return result.when(success: (d) => d, onFailure: (_) => []);
});

final eventsTodayProvider = FutureProvider<List<AppEvent>>((ref) async {
  final result = await ref.watch(placesRepositoryProvider).getEventsToday();
  return result.when(success: (d) => d, onFailure: (_) => []);
});

final nearbyPlacesProvider = FutureProvider<List<Place>>((ref) async {
  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return [];
    }
    final pos = await Geolocator.getCurrentPosition();
    final result = await ref.watch(placesRepositoryProvider).getNearby(
          latitude: pos.latitude,
          longitude: pos.longitude,
        );
    return result.when(success: (d) => d, onFailure: (_) => []);
  } catch (_) {
    return [];
  }
});

final searchFiltersProvider = StateProvider<SearchFilters>((ref) => const SearchFilters());

final searchResultsProvider = FutureProvider<List<Place>>((ref) async {
  final filters = ref.watch(searchFiltersProvider);
  final result = await ref.watch(placesRepositoryProvider).search(filters);
  return result.when(success: (d) => d, onFailure: (_) => []);
});

final placeDetailProvider = FutureProvider.family<Place?, String>((ref, id) async {
  final result = await ref.watch(placesRepositoryProvider).getPlaceById(id);
  return result.when(success: (d) => d, onFailure: (_) => null);
});

final premiumDetailsProvider =
    FutureProvider.family<PlacePremiumDetails?, String>((ref, id) async {
  final isPremium = ref.watch(isPremiumProvider).valueOrNull ?? false;
  if (!isPremium) return null;
  final result = await ref.watch(placesRepositoryProvider).getPremiumDetails(id);
  return result.when(success: (d) => d, onFailure: (_) => null);
});

final isPremiumProvider = FutureProvider<bool>((ref) async {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user?.isPremium == true) return true;
  final result = await ref.watch(subscriptionRepositoryProvider).isPremiumActive();
  return result.when(success: (v) => v, onFailure: (_) => false);
});

final favoriteIdsProvider = StreamProvider<List<String>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(favoritesRepositoryProvider).watchFavoriteIds(user.uid);
});

final commentsProvider = StreamProvider.family<List<PlaceComment>, String>((ref, placeId) {
  return ref.watch(commentsRepositoryProvider).watchComments(placeId);
});

final pendingSubmissionsProvider = StreamProvider<List<Submission>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null || !user.isAdmin) return Stream.value([]);
  return ref.watch(submissionsRepositoryProvider).watchPendingSubmissions();
});

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  final user = ref.watch(authStateProvider).valueOrNull;
  if (user == null) return Stream.value([]);
  return ref.watch(notificationsRepositoryProvider).watchNotifications(user.uid);
});

/// Recommended places based on favorited categories (rule-based starter).
final recommendedPlacesProvider = FutureProvider<List<Place>>((ref) async {
  final trending = await ref.watch(trendingPlacesProvider.future);
  return trending.take(6).toList();
});

/// Seasonal picks — places whose bestSeason matches current month name.
final seasonalPlacesProvider = FutureProvider<List<Place>>((ref) async {
  final result = await ref.watch(placesRepositoryProvider).getTrending(limit: 30);
  final places = result.when(success: (d) => d, onFailure: (_) => <Place>[]);
  final month = _monthName(DateTime.now().month);
  return places.where((p) => p.bestSeason.contains(month)).take(8).toList();
});

String _monthName(int month) => const [
      'january',
      'february',
      'march',
      'april',
      'may',
      'june',
      'july',
      'august',
      'september',
      'october',
      'november',
      'december',
    ][month - 1];

/// All approved places for map markers.
final mapPlacesProvider = FutureProvider<List<Place>>((ref) async {
  final result = await ref.watch(placesRepositoryProvider).search(
        const SearchFilters(sortBy: SearchSort.trending),
        limit: 100,
      );
  return result.when(success: (d) => d, onFailure: (_) => []);
});
