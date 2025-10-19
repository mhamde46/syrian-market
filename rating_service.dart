import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'rating_model.dart';

class RatingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _ratingsCollection = 'ratings';
  final String _ratingSummariesCollection = 'rating_summaries';

  // Add a new rating
  Future<String?> addRating(RatingModel rating) async {
    try {
      final docRef =
          await _firestore.collection(_ratingsCollection).add(rating.toMap());

      // Update the rating with the generated ID
      await docRef.update({'id': docRef.id});

      // Update rating summary for the rated user
      await _updateRatingSummary(rating.toUserId);

      return docRef.id;
    } catch (e) {
      throw 'حدث خطأ أثناء إضافة التقييم: $e';
    }
  }

  // Get rating by ID
  Future<RatingModel?> getRating(String ratingId) async {
    try {
      final doc =
          await _firestore.collection(_ratingsCollection).doc(ratingId).get();

      if (doc.exists && doc.data() != null) {
        return RatingModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب التقييم: $e';
    }
  }

  // Get ratings for a user
  Future<List<RatingModel>> getUserRatings({
    required String userId,
    RatingType? type,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection(_ratingsCollection)
          .where('toUserId', isEqualTo: userId);

      if (type != null) {
        query = query.where('type', isEqualTo: type.name);
      }

      query = query.orderBy('createdAt', descending: true);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) =>
              RatingModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب التقييمات: $e';
    }
  }

  // Get ratings given by a user
  Future<List<RatingModel>> getRatingsGivenByUser({
    required String userId,
    RatingType? type,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore
          .collection(_ratingsCollection)
          .where('fromUserId', isEqualTo: userId);

      if (type != null) {
        query = query.where('type', isEqualTo: type.name);
      }

      query = query.orderBy('createdAt', descending: true).limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) =>
              RatingModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب التقييمات المعطاة: $e';
    }
  }

  // Get product ratings
  Future<List<RatingModel>> getProductRatings({
    required String productId,
    int limit = 20,
  }) async {
    try {
      final query = _firestore
          .collection(_ratingsCollection)
          .where('productId', isEqualTo: productId)
          .where('type', isEqualTo: RatingType.product.name)
          .orderBy('createdAt', descending: true)
          .limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) =>
              RatingModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب تقييمات المنتج: $e';
    }
  }

  // Check if user can rate another user for a specific transaction
  Future<bool> canUserRate({
    required String fromUserId,
    required String toUserId,
    required RatingType type,
    String? transactionId,
    String? productId,
  }) async {
    try {
      Query query = _firestore
          .collection(_ratingsCollection)
          .where('fromUserId', isEqualTo: fromUserId)
          .where('toUserId', isEqualTo: toUserId)
          .where('type', isEqualTo: type.name);

      if (transactionId != null) {
        query = query.where('transactionId', isEqualTo: transactionId);
      }

      if (productId != null) {
        query = query.where('productId', isEqualTo: productId);
      }

      final querySnapshot = await query.get();

      // User can rate if no existing rating found
      return querySnapshot.docs.isEmpty;
    } catch (e) {
      throw 'حدث خطأ أثناء التحقق من إمكانية التقييم: $e';
    }
  }

  // Update rating
  Future<void> updateRating(
      String ratingId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
      await _firestore
          .collection(_ratingsCollection)
          .doc(ratingId)
          .update(updates);

      // Get the rating to update summary
      final rating = await getRating(ratingId);
      if (rating != null) {
        await _updateRatingSummary(rating.toUserId);
      }
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث التقييم: $e';
    }
  }

  // Delete rating
  Future<void> deleteRating(String ratingId) async {
    try {
      final rating = await getRating(ratingId);
      await _firestore.collection(_ratingsCollection).doc(ratingId).delete();

      // Update rating summary
      if (rating != null) {
        await _updateRatingSummary(rating.toUserId);
      }
    } catch (e) {
      throw 'حدث خطأ أثناء حذف التقييم: $e';
    }
  }

  // Get user rating summary
  Future<UserRatingSummary> getUserRatingSummary(String userId) async {
    try {
      final doc = await _firestore
          .collection(_ratingSummariesCollection)
          .doc(userId)
          .get();

      if (doc.exists && doc.data() != null) {
        return UserRatingSummary.fromMap(doc.data()!);
      } else {
        // Calculate summary from ratings if not cached
        final ratings = await getUserRatings(userId: userId, limit: 1000);
        return UserRatingSummary.fromRatings(userId, ratings);
      }
    } catch (e) {
      throw 'حدث خطأ أثناء جلب ملخص التقييمات: $e';
    }
  }

  // Update user rating summary (called after adding/updating/deleting ratings)
  Future<void> _updateRatingSummary(String userId) async {
    try {
      final ratings = await getUserRatings(userId: userId, limit: 1000);
      final summary = UserRatingSummary.fromRatings(userId, ratings);

      await _firestore
          .collection(_ratingSummariesCollection)
          .doc(userId)
          .set(summary.toMap());
    } catch (e) {
      debugPrint('Error updating rating summary: $e');
    }
  }

  // Get top rated users
  Future<List<UserRatingSummary>> getTopRatedUsers({
    RatingType? type,
    int limit = 10,
  }) async {
    try {
      Query query = _firestore
          .collection(_ratingSummariesCollection)
          .where('totalRatings', isGreaterThan: 0)
          .orderBy('totalRatings', descending: false)
          .orderBy('averageRating', descending: true);

      query = query.limit(limit);

      final querySnapshot = await query.get();

      List<UserRatingSummary> summaries = querySnapshot.docs
          .map((doc) => UserRatingSummary.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();

      // Filter by type if specified
      if (type != null) {
        summaries = summaries.where((summary) {
          switch (type) {
            case RatingType.seller:
              return summary.sellerRatings > 0;
            case RatingType.buyer:
              return summary.buyerRatings > 0;
            case RatingType.product:
              return true; // Product ratings are included in overall rating
          }
        }).toList();

        // Sort by specific type average rating
        summaries.sort((a, b) {
          double aRating = type == RatingType.seller
              ? a.sellerAverageRating
              : a.buyerAverageRating;
          double bRating = type == RatingType.seller
              ? b.sellerAverageRating
              : b.buyerAverageRating;
          return bRating.compareTo(aRating);
        });
      }

      return summaries;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب أفضل المقيمين: $e';
    }
  }

  // Get recent ratings
  Future<List<RatingModel>> getRecentRatings({
    RatingType? type,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore.collection(_ratingsCollection);

      if (type != null) {
        query = query.where('type', isEqualTo: type.name);
      }

      query = query.orderBy('createdAt', descending: true).limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) =>
              RatingModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب التقييمات الحديثة: $e';
    }
  }

  // Search ratings by review content
  Future<List<RatingModel>> searchRatings({
    required String searchTerm,
    RatingType? type,
    double? minRating,
    double? maxRating,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore.collection(_ratingsCollection);

      if (type != null) {
        query = query.where('type', isEqualTo: type.name);
      }

      if (minRating != null) {
        query = query.where('rating', isGreaterThanOrEqualTo: minRating);
      }

      if (maxRating != null) {
        query = query.where('rating', isLessThanOrEqualTo: maxRating);
      }

      query = query.orderBy('createdAt', descending: true).limit(limit);

      final querySnapshot = await query.get();

      List<RatingModel> ratings = querySnapshot.docs
          .map((doc) =>
              RatingModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();

      // Filter by search term (client-side filtering for review content)
      if (searchTerm.isNotEmpty) {
        final searchTermLower = searchTerm.toLowerCase();
        ratings = ratings.where((rating) {
          return rating.review != null &&
              rating.review!.toLowerCase().contains(searchTermLower);
        }).toList();
      }

      return ratings;
    } catch (e) {
      throw 'حدث خطأ أثناء البحث في التقييمات: $e';
    }
  }

  // Get ratings stream for real-time updates
  Stream<List<RatingModel>> getUserRatingsStream({
    required String userId,
    RatingType? type,
    int limit = 20,
  }) {
    Query query = _firestore
        .collection(_ratingsCollection)
        .where('toUserId', isEqualTo: userId);

    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }

    query = query.orderBy('createdAt', descending: true).limit(limit);

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              RatingModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    });
  }

  // Get user rating summary stream
  Stream<UserRatingSummary> getUserRatingSummaryStream(String userId) {
    return _firestore
        .collection(_ratingSummariesCollection)
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserRatingSummary.fromMap(doc.data()!);
      } else {
        return UserRatingSummary.fromRatings(userId, []);
      }
    });
  }

  // Bulk update rating summaries (for maintenance)
  Future<void> updateAllRatingSummaries() async {
    try {
      // Get all unique user IDs from ratings
      final ratingsSnapshot =
          await _firestore.collection(_ratingsCollection).get();
      final userIds = <String>{};

      for (final doc in ratingsSnapshot.docs) {
        final data = doc.data();
        if (data['toUserId'] != null) {
          userIds.add(data['toUserId']);
        }
      }

      // Update summary for each user
      for (final userId in userIds) {
        await _updateRatingSummary(userId);
      }
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث ملخصات التقييمات: $e';
    }
  }
}
