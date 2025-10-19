import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'auction_model.dart';

class AuctionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'auctions';

  // Create a new auction
  Future<String?> createAuction(AuctionModel auction) async {
    try {
      final docRef =
          await _firestore.collection(_collection).add(auction.toMap());

      // Update the auction with the generated ID
      await docRef.update({'id': docRef.id});

      return docRef.id;
    } catch (e) {
      throw 'حدث خطأ أثناء إنشاء المزاد: $e';
    }
  }

  // Get auction by ID
  Future<AuctionModel?> getAuction(String auctionId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(auctionId).get();

      if (doc.exists && doc.data() != null) {
        return AuctionModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب المزاد: $e';
    }
  }

  // Get all auctions with optional filters
  Future<List<AuctionModel>> getAuctions({
    AuctionStatus? status,
    String? category,
    String? sellerId,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore.collection(_collection);

      // Apply filters
      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      if (sellerId != null && sellerId.isNotEmpty) {
        query = query.where('sellerId', isEqualTo: sellerId);
      }

      // Order by end time for active auctions, creation time for others
      if (status == AuctionStatus.active) {
        query = query.orderBy('endTime', descending: false);
      } else {
        query = query.orderBy('createdAt', descending: true);
      }

      // Apply pagination
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => AuctionModel.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب المزادات: $e';
    }
  }

  // Get active auctions
  Future<List<AuctionModel>> getActiveAuctions({int limit = 20}) async {
    return getAuctions(status: AuctionStatus.active, limit: limit);
  }

  // Get ended auctions
  Future<List<AuctionModel>> getEndedAuctions({int limit = 20}) async {
    return getAuctions(status: AuctionStatus.ended, limit: limit);
  }

  // Get seller's auctions
  Future<List<AuctionModel>> getSellerAuctions(String sellerId,
      {int limit = 20}) async {
    return getAuctions(sellerId: sellerId, limit: limit);
  }

  // Place a bid on an auction
  Future<bool> placeBid({
    required String auctionId,
    required String bidderId,
    required String bidderName,
    required double bidAmount,
  }) async {
    try {
      return await _firestore.runTransaction((transaction) async {
        // Get current auction data
        final auctionRef = _firestore.collection(_collection).doc(auctionId);
        final auctionDoc = await transaction.get(auctionRef);

        if (!auctionDoc.exists) {
          throw 'المزاد غير موجود';
        }

        final auction = AuctionModel.fromMap(auctionDoc.data()!);

        // Validate bid
        if (!auction.isActive) {
          throw 'المزاد غير نشط';
        }

        if (bidAmount <= auction.currentBid) {
          throw 'يجب أن تكون المزايدة أعلى من المزايدة الحالية';
        }

        if (bidAmount < auction.minimumBid) {
          throw 'الحد الأدنى للمزايدة هو ${auction.formattedMinimumBid}';
        }

        if (auction.sellerId == bidderId) {
          throw 'لا يمكن للبائع المزايدة على منتجه';
        }

        // Create new bid
        final newBid = BidModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          bidderId: bidderId,
          bidderName: bidderName,
          amount: bidAmount,
          timestamp: DateTime.now(),
        );

        // Update auction with new bid
        final updatedBids = List<BidModel>.from(auction.bids)..add(newBid);

        // Auto-extend auction if needed (last 5 minutes)
        DateTime newEndTime = auction.endTime;
        if (auction.autoExtend &&
            auction.endTime.difference(DateTime.now()).inMinutes <= 5) {
          newEndTime = DateTime.now().add(const Duration(minutes: 5));
        }

        transaction.update(auctionRef, {
          'currentBid': bidAmount,
          'bidCount': auction.bidCount + 1,
          'bids': updatedBids.map((bid) => bid.toMap()).toList(),
          'endTime': newEndTime.millisecondsSinceEpoch,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });

        return true;
      });
    } catch (e) {
      throw 'حدث خطأ أثناء المزايدة: $e';
    }
  }

  // Update auction status
  Future<void> updateAuctionStatus(
      String auctionId, AuctionStatus status) async {
    try {
      await _firestore.collection(_collection).doc(auctionId).update({
        'status': status.name,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث حالة المزاد: $e';
    }
  }

  // End auction and determine winner
  Future<void> endAuction(String auctionId) async {
    try {
      await _firestore.runTransaction((transaction) async {
        final auctionRef = _firestore.collection(_collection).doc(auctionId);
        final auctionDoc = await transaction.get(auctionRef);

        if (!auctionDoc.exists) {
          throw 'المزاد غير موجود';
        }

        final auction = AuctionModel.fromMap(auctionDoc.data()!);

        if (auction.status != AuctionStatus.active) {
          throw 'المزاد غير نشط';
        }

        // Determine winner
        final highestBid = auction.highestBid;
        String? winnerId;
        String? winnerName;

        if (highestBid != null && auction.reservePriceMet) {
          winnerId = highestBid.bidderId;
          winnerName = highestBid.bidderName;
        }

        transaction.update(auctionRef, {
          'status': AuctionStatus.ended.name,
          'winnerId': winnerId,
          'winnerName': winnerName,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });
      });
    } catch (e) {
      throw 'حدث خطأ أثناء إنهاء المزاد: $e';
    }
  }

  // Cancel auction
  Future<void> cancelAuction(String auctionId, String reason) async {
    try {
      await _firestore.collection(_collection).doc(auctionId).update({
        'status': AuctionStatus.cancelled.name,
        'additionalInfo': {'cancellationReason': reason},
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw 'حدث خطأ أثناء إلغاء المزاد: $e';
    }
  }

  // Increment view count
  Future<void> incrementViewCount(String auctionId) async {
    try {
      await _firestore.collection(_collection).doc(auctionId).update({
        'viewCount': FieldValue.increment(1),
      });
    } catch (e) {
      // Silently fail for view count increment
      debugPrint('Error incrementing auction view count: $e');
    }
  }

  // Get auction bids
  Future<List<BidModel>> getAuctionBids(String auctionId) async {
    try {
      final auction = await getAuction(auctionId);
      return auction?.bids ?? [];
    } catch (e) {
      throw 'حدث خطأ أثناء جلب المزايدات: $e';
    }
  }

  // Search auctions
  Future<List<AuctionModel>> searchAuctions({
    required String searchTerm,
    String? category,
    AuctionStatus? status,
    double? minPrice,
    double? maxPrice,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore.collection(_collection);

      // Apply filters
      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      if (minPrice != null) {
        query = query.where('currentBid', isGreaterThanOrEqualTo: minPrice);
      }

      if (maxPrice != null) {
        query = query.where('currentBid', isLessThanOrEqualTo: maxPrice);
      }

      query = query.orderBy('createdAt', descending: true);
      query = query.limit(limit);

      final querySnapshot = await query.get();

      List<AuctionModel> auctions = querySnapshot.docs
          .map((doc) => AuctionModel.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();

      // Filter by search term (client-side filtering)
      if (searchTerm.isNotEmpty) {
        final searchTermLower = searchTerm.toLowerCase();
        auctions = auctions.where((auction) {
          return auction.productName.toLowerCase().contains(searchTermLower) ||
              auction.productDescription
                  .toLowerCase()
                  .contains(searchTermLower);
        }).toList();
      }

      return auctions;
    } catch (e) {
      throw 'حدث خطأ أثناء البحث في المزادات: $e';
    }
  }

  // Get auctions stream for real-time updates
  Stream<List<AuctionModel>> getAuctionsStream({
    AuctionStatus? status,
    String? category,
    String? sellerId,
    int limit = 20,
  }) {
    Query query = _firestore.collection(_collection);

    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    if (sellerId != null && sellerId.isNotEmpty) {
      query = query.where('sellerId', isEqualTo: sellerId);
    }

    if (status == AuctionStatus.active) {
      query = query.orderBy('endTime', descending: false);
    } else {
      query = query.orderBy('createdAt', descending: true);
    }

    query = query.limit(limit);

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => AuctionModel.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    });
  }

  // Get auction stream for real-time updates of a single auction
  Stream<AuctionModel?> getAuctionStream(String auctionId) {
    return _firestore
        .collection(_collection)
        .doc(auctionId)
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return AuctionModel.fromMap(doc.data()!);
      }
      return null;
    });
  }

  // Check and update expired auctions (should be called periodically)
  Future<void> checkExpiredAuctions() async {
    try {
      final now = DateTime.now();
      final query = _firestore
          .collection(_collection)
          .where('status', isEqualTo: AuctionStatus.active.name)
          .where('endTime', isLessThan: now.millisecondsSinceEpoch);

      final querySnapshot = await query.get();

      final batch = _firestore.batch();

      for (final doc in querySnapshot.docs) {
        final auction = AuctionModel.fromMap(doc.data());
        final highestBid = auction.highestBid;

        String? winnerId;
        String? winnerName;

        if (highestBid != null && auction.reservePriceMet) {
          winnerId = highestBid.bidderId;
          winnerName = highestBid.bidderName;
        }

        batch.update(doc.reference, {
          'status': AuctionStatus.ended.name,
          'winnerId': winnerId,
          'winnerName': winnerName,
          'updatedAt': now.millisecondsSinceEpoch,
        });
      }

      await batch.commit();
    } catch (e) {
      debugPrint('Error checking expired auctions: $e');
    }
  }
}
