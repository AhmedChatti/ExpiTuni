import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/errors/failures.dart';
import '../../core/errors/result.dart';
import '../../core/models/app_models.dart';

/// Contract for place discovery and CRUD.
abstract class PlacesRepository {
  Future<Result<List<Place>>> getTrending({int limit = 10});
  Future<Result<List<Place>>> getFeatured({int limit = 10});
  Future<Result<List<Place>>> getTopRated({int limit = 10});
  Future<Result<List<Place>>> getNewlyAdded({int limit = 10});
  Future<Result<List<Place>>> getHiddenGems({int limit = 10});
  Future<Result<List<Place>>> getNearby({
    required double latitude,
    required double longitude,
    double radiusKm = 25,
    int limit = 15,
  });
  Future<Result<List<Place>>> search(SearchFilters filters, {int limit = 30});
  Future<Result<List<AppEvent>>> getEventsToday({int limit = 10});
  Future<Result<Place?>> getPlaceById(String id);
  Future<Result<PlacePremiumDetails?>> getPremiumDetails(String placeId);
  Future<Result<void>> incrementViewCount(String placeId);
}

/// Contract for favorites.
abstract class FavoritesRepository {
  Stream<List<String>> watchFavoriteIds(String userId);
  Future<Result<void>> toggleFavorite(String userId, String placeId);
  Future<Result<bool>> isFavorite(String userId, String placeId);
}

/// Contract for comments.
abstract class CommentsRepository {
  Stream<List<PlaceComment>> watchComments(String placeId);
  Future<Result<void>> addComment({
    required String placeId,
    required String userId,
    required String userDisplayName,
    required String text,
    required int rating,
    String? userPhotoUrl,
  });
  Future<Result<void>> reportComment(String commentId, String reportedBy, String reason);
}

/// Contract for submissions.
abstract class SubmissionsRepository {
  Future<Result<void>> submitNewPlace({
    required String userId,
    required Map<String, dynamic> proposedData,
  });
  Future<Result<void>> submitEdit({
    required String userId,
    required String targetPlaceId,
    required Map<String, dynamic> proposedData,
  });
  Stream<List<Submission>> watchPendingSubmissions();
  Future<Result<void>> approveSubmission(String submissionId, String adminId);
  Future<Result<void>> rejectSubmission(String submissionId, String adminId, String notes);
}

/// Contract for notifications inbox.
abstract class NotificationsRepository {
  Stream<List<AppNotification>> watchNotifications(String userId);
  Future<Result<void>> markAsRead(String userId, String notificationId);
}

/// Contract for premium subscriptions.
abstract class SubscriptionRepository {
  Future<Result<bool>> isPremiumActive();
  Future<Result<void>> purchaseMonthly();
  Future<Result<void>> purchaseAnnual();
  Future<Result<void>> restorePurchases();
}

/// Contract for user profile data.
abstract class UserRepository {
  Future<Result<Map<String, dynamic>?>> getUserProfile(String userId);
  Future<Result<void>> updatePreferredLanguage(String userId, String language);
}

final firestoreProvider = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);

final placesRepositoryProvider = Provider<PlacesRepository>((ref) {
  return FirestorePlacesRepository(ref.watch(firestoreProvider));
});

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  return FirestoreFavoritesRepository(ref.watch(firestoreProvider));
});

final commentsRepositoryProvider = Provider<CommentsRepository>((ref) {
  return FirestoreCommentsRepository(ref.watch(firestoreProvider));
});

final submissionsRepositoryProvider = Provider<SubmissionsRepository>((ref) {
  return FirestoreSubmissionsRepository(ref.watch(firestoreProvider));
});

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return FirestoreNotificationsRepository(ref.watch(firestoreProvider));
});

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return MockSubscriptionRepository();
});

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return FirestoreUserRepository(ref.watch(firestoreProvider));
});

/// Firestore implementation for places.
class FirestorePlacesRepository implements PlacesRepository {
  FirestorePlacesRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _places =>
      _firestore.collection('places');

  Query<Map<String, dynamic>> _approvedQuery() =>
      _places.where('status', isEqualTo: 'approved');

  @override
  Future<Result<List<Place>>> getTrending({int limit = 10}) async {
    try {
      final snap = await _approvedQuery()
          .orderBy('popularityScore', descending: true)
          .limit(limit)
          .get();
      return Success(snap.docs.map(PlaceMapper.fromFirestore).toList());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<List<Place>>> getFeatured({int limit = 10}) async {
    try {
      final snap = await _approvedQuery()
          .where('isFeatured', isEqualTo: true)
          .limit(limit)
          .get();
      return Success(snap.docs.map(PlaceMapper.fromFirestore).toList());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<List<Place>>> getTopRated({int limit = 10}) async {
    try {
      final snap = await _approvedQuery()
          .orderBy('ratingAverage', descending: true)
          .limit(limit)
          .get();
      return Success(snap.docs.map(PlaceMapper.fromFirestore).toList());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<List<Place>>> getNewlyAdded({int limit = 10}) async {
    try {
      final snap = await _approvedQuery()
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();
      return Success(snap.docs.map(PlaceMapper.fromFirestore).toList());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<List<Place>>> getHiddenGems({int limit = 10}) async {
    try {
      final snap = await _approvedQuery()
          .where('isHiddenGem', isEqualTo: true)
          .limit(limit)
          .get();
      return Success(snap.docs.map(PlaceMapper.fromFirestore).toList());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<List<Place>>> getNearby({
    required double latitude,
    required double longitude,
    double radiusKm = 25,
    int limit = 15,
  }) async {
    try {
      final snap = await _approvedQuery().limit(100).get();
      final places = snap.docs.map(PlaceMapper.fromFirestore).where((p) {
        if (p.geo == null) return false;
        final meters = Geolocator.distanceBetween(
          latitude,
          longitude,
          p.geo!.latitude,
          p.geo!.longitude,
        );
        return meters <= radiusKm * 1000;
      }).take(limit).toList();
      return Success(places);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<List<Place>>> search(SearchFilters filters, {int limit = 30}) async {
    try {
      Query<Map<String, dynamic>> query = _approvedQuery();

      if (filters.city != null && filters.city!.isNotEmpty) {
        query = query.where('city', isEqualTo: filters.city);
      }
      if (filters.governorate != null && filters.governorate!.isNotEmpty) {
        query = query.where('governorate', isEqualTo: filters.governorate);
      }
      if (filters.category != null) {
        query = query.where('category', isEqualTo: filters.category!.firestoreValue);
      }
      if (filters.familyFriendly == true) {
        query = query.where('familyFriendly', isEqualTo: true);
      }

      query = switch (filters.sortBy) {
        SearchSort.trending => query.orderBy('popularityScore', descending: true),
        SearchSort.rating => query.orderBy('ratingAverage', descending: true),
        SearchSort.newest => query.orderBy('createdAt', descending: true),
        SearchSort.distance => query.orderBy('popularityScore', descending: true),
      };

      final snap = await query.limit(limit).get();
      var places = snap.docs.map(PlaceMapper.fromFirestore).toList();

      if (filters.minRating != null) {
        places = places.where((p) => p.ratingAverage >= filters.minRating!).toList();
      }
      if (filters.freeOnly == true) {
        places = places.where((p) => p.entranceIsFree).toList();
      }

      return Success(places);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<List<AppEvent>>> getEventsToday({int limit = 10}) async {
    try {
      final now = DateTime.now();
      final start = DateTime(now.year, now.month, now.day);
      final end = start.add(const Duration(days: 1));
      final snap = await _firestore
          .collection('events')
          .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
          .where('date', isLessThan: Timestamp.fromDate(end))
          .limit(limit)
          .get();
      final events = snap.docs.map((d) {
        final data = d.data();
        return AppEvent(
          id: d.id,
          title: data['title'] as String? ?? '',
          description: data['description'] as String? ?? '',
          city: data['city'] as String? ?? '',
          date: (data['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
          placeId: data['placeId'] as String?,
          coverImage: data['coverImage'] as String?,
        );
      }).toList();
      return Success(events);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<Place?>> getPlaceById(String id) async {
    try {
      final doc = await _places.doc(id).get();
      if (!doc.exists) return const Success(null);
      return Success(PlaceMapper.fromFirestore(doc));
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<PlacePremiumDetails?>> getPremiumDetails(String placeId) async {
    try {
      final doc = await _places.doc(placeId).collection('premiumDetails').doc('full').get();
      if (!doc.exists) return const Success(null);
      final data = doc.data() ?? {};
      return Success(
        PlacePremiumDetails(
          fullDescription: LocalizedText.fromMap(data['description'] as Map<String, dynamic>?),
          geo: data['geo'] as GeoPoint,
          photos: List<String>.from(data['photos'] as List? ?? []),
        ),
      );
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> incrementViewCount(String placeId) async {
    try {
      await _places.doc(placeId).update({'viewsCount': FieldValue.increment(1)});
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}

class FirestoreFavoritesRepository implements FavoritesRepository {
  FirestoreFavoritesRepository(this._firestore);
  final FirebaseFirestore _firestore;

  @override
  Stream<List<String>> watchFavoriteIds(String userId) {
    return _firestore
        .collection('favorites')
        .doc(userId)
        .collection('items')
        .snapshots()
        .map((s) => s.docs.map((d) => d.id).toList());
  }

  @override
  Future<Result<void>> toggleFavorite(String userId, String placeId) async {
    try {
      final ref = _firestore.collection('favorites').doc(userId).collection('items').doc(placeId);
      final doc = await ref.get();
      if (doc.exists) {
        await ref.delete();
      } else {
        await ref.set({'placeId': placeId, 'addedAt': FieldValue.serverTimestamp()});
      }
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<bool>> isFavorite(String userId, String placeId) async {
    try {
      final doc = await _firestore.collection('favorites').doc(userId).collection('items').doc(placeId).get();
      return Success(doc.exists);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}

class FirestoreCommentsRepository implements CommentsRepository {
  FirestoreCommentsRepository(this._firestore);
  final FirebaseFirestore _firestore;

  @override
  Stream<List<PlaceComment>> watchComments(String placeId) {
    return _firestore
        .collection('places')
        .doc(placeId)
        .collection('comments')
        .where('status', isEqualTo: 'visible')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) {
              final data = d.data();
              return PlaceComment(
                id: d.id,
                userId: data['userId'] as String? ?? '',
                userDisplayName: data['userDisplayName'] as String? ?? '',
                userPhotoUrl: data['userPhotoUrl'] as String?,
                text: data['text'] as String? ?? '',
                rating: data['rating'] as int? ?? 5,
                photos: List<String>.from(data['photos'] as List? ?? []),
                likesCount: data['likesCount'] as int? ?? 0,
                status: data['status'] as String? ?? 'visible',
                createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              );
            }).toList());
  }

  @override
  Future<Result<void>> addComment({
    required String placeId,
    required String userId,
    required String userDisplayName,
    required String text,
    required int rating,
    String? userPhotoUrl,
  }) async {
    try {
      await _firestore.collection('places').doc(placeId).collection('comments').add({
        'userId': userId,
        'userDisplayName': userDisplayName,
        'userPhotoUrl': userPhotoUrl,
        'text': text,
        'rating': rating,
        'photos': [],
        'likesCount': 0,
        'status': 'visible',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> reportComment(String commentId, String reportedBy, String reason) async {
    try {
      await _firestore.collection('reports').add({
        'type': 'comment',
        'targetId': commentId,
        'reportedBy': reportedBy,
        'reason': reason,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}

class FirestoreSubmissionsRepository implements SubmissionsRepository {
  FirestoreSubmissionsRepository(this._firestore);
  final FirebaseFirestore _firestore;

  @override
  Future<Result<void>> submitNewPlace({
    required String userId,
    required Map<String, dynamic> proposedData,
  }) async {
    try {
      await _firestore.collection('submissions').add({
        'type': 'new_place',
        'targetPlaceId': null,
        'proposedData': proposedData,
        'submittedBy': userId,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> submitEdit({
    required String userId,
    required String targetPlaceId,
    required Map<String, dynamic> proposedData,
  }) async {
    try {
      await _firestore.collection('submissions').add({
        'type': 'edit',
        'targetPlaceId': targetPlaceId,
        'proposedData': proposedData,
        'submittedBy': userId,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      });
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Stream<List<Submission>> watchPendingSubmissions() {
    return _firestore
        .collection('submissions')
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) {
              final data = d.data();
              return Submission(
                id: d.id,
                type: data['type'] as String? ?? 'new_place',
                proposedData: Map<String, dynamic>.from(data['proposedData'] as Map? ?? {}),
                submittedBy: data['submittedBy'] as String? ?? '',
                status: data['status'] as String? ?? 'pending',
                createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
                targetPlaceId: data['targetPlaceId'] as String?,
                reviewNotes: data['reviewNotes'] as String?,
              );
            }).toList());
  }

  @override
  Future<Result<void>> approveSubmission(String submissionId, String adminId) async {
    try {
      await _firestore.collection('submissions').doc(submissionId).update({
        'status': 'approved',
        'reviewedBy': adminId,
        'reviewNotes': 'Approved',
      });
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> rejectSubmission(String submissionId, String adminId, String notes) async {
    try {
      await _firestore.collection('submissions').doc(submissionId).update({
        'status': 'rejected',
        'reviewedBy': adminId,
        'reviewNotes': notes,
      });
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}

class FirestoreNotificationsRepository implements NotificationsRepository {
  FirestoreNotificationsRepository(this._firestore);
  final FirebaseFirestore _firestore;

  @override
  Stream<List<AppNotification>> watchNotifications(String userId) {
    return _firestore
        .collection('notifications')
        .doc(userId)
        .collection('items')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map((d) {
              final data = d.data();
              return AppNotification(
                id: d.id,
                title: data['title'] as String? ?? '',
                body: data['body'] as String? ?? '',
                type: data['type'] as String? ?? 'general',
                relatedPlaceId: data['relatedPlaceId'] as String?,
                isRead: data['isRead'] as bool? ?? false,
                createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
              );
            }).toList());
  }

  @override
  Future<Result<void>> markAsRead(String userId, String notificationId) async {
    try {
      await _firestore
          .collection('notifications')
          .doc(userId)
          .collection('items')
          .doc(notificationId)
          .update({'isRead': true});
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}

/// Mock subscription until RevenueCat is wired.
class MockSubscriptionRepository implements SubscriptionRepository {
  static bool _premium = false;

  @override
  Future<Result<bool>> isPremiumActive() async => Success(_premium);

  @override
  Future<Result<void>> purchaseMonthly() async {
    _premium = true;
    return const Success(null);
  }

  @override
  Future<Result<void>> purchaseAnnual() async {
    _premium = true;
    return const Success(null);
  }

  @override
  Future<Result<void>> restorePurchases() async => Success(_premium);
}

class FirestoreUserRepository implements UserRepository {
  FirestoreUserRepository(this._firestore);
  final FirebaseFirestore _firestore;

  @override
  Future<Result<Map<String, dynamic>?>> getUserProfile(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      return Success(doc.data());
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> updatePreferredLanguage(String userId, String language) async {
    try {
      await _firestore.collection('users').doc(userId).update({'preferredLanguage': language});
      return const Success(null);
    } catch (e) {
      return Error(mapExceptionToFailure(e));
    }
  }
}
