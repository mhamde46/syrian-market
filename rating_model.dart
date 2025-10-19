enum RatingType {
  seller,
  buyer,
  product,
}

class RatingModel {
  final String id;
  final String fromUserId;
  final String fromUserName;
  final String toUserId;
  final String toUserName;
  final RatingType type;
  final double rating; // 1-5 stars
  final String? review;
  final String? productId;
  final String? productName;
  final String? auctionId;
  final String? transactionId;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final bool isVerified; // Only verified purchases can rate
  final Map<String, dynamic>? additionalInfo;

  RatingModel({
    required this.id,
    required this.fromUserId,
    required this.fromUserName,
    required this.toUserId,
    required this.toUserName,
    required this.type,
    required this.rating,
    this.review,
    this.productId,
    this.productName,
    this.auctionId,
    this.transactionId,
    required this.createdAt,
    this.updatedAt,
    this.isVerified = false,
    this.additionalInfo,
  });

  // Convert RatingModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fromUserId': fromUserId,
      'fromUserName': fromUserName,
      'toUserId': toUserId,
      'toUserName': toUserName,
      'type': type.name,
      'rating': rating,
      'review': review,
      'productId': productId,
      'productName': productName,
      'auctionId': auctionId,
      'transactionId': transactionId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
      'isVerified': isVerified,
      'additionalInfo': additionalInfo,
    };
  }

  // Create RatingModel from Firestore Map
  factory RatingModel.fromMap(Map<String, dynamic> map) {
    return RatingModel(
      id: map['id'] ?? '',
      fromUserId: map['fromUserId'] ?? '',
      fromUserName: map['fromUserName'] ?? '',
      toUserId: map['toUserId'] ?? '',
      toUserName: map['toUserName'] ?? '',
      type: RatingType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => RatingType.seller,
      ),
      rating: (map['rating'] ?? 0.0).toDouble(),
      review: map['review'],
      productId: map['productId'],
      productName: map['productName'],
      auctionId: map['auctionId'],
      transactionId: map['transactionId'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
      isVerified: map['isVerified'] ?? false,
      additionalInfo: map['additionalInfo'],
    );
  }

  // Create a copy of RatingModel with updated fields
  RatingModel copyWith({
    String? id,
    String? fromUserId,
    String? fromUserName,
    String? toUserId,
    String? toUserName,
    RatingType? type,
    double? rating,
    String? review,
    String? productId,
    String? productName,
    String? auctionId,
    String? transactionId,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isVerified,
    Map<String, dynamic>? additionalInfo,
  }) {
    return RatingModel(
      id: id ?? this.id,
      fromUserId: fromUserId ?? this.fromUserId,
      fromUserName: fromUserName ?? this.fromUserName,
      toUserId: toUserId ?? this.toUserId,
      toUserName: toUserName ?? this.toUserName,
      type: type ?? this.type,
      rating: rating ?? this.rating,
      review: review ?? this.review,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      auctionId: auctionId ?? this.auctionId,
      transactionId: transactionId ?? this.transactionId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isVerified: isVerified ?? this.isVerified,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  // Helper methods
  String get typeDisplayName {
    switch (type) {
      case RatingType.seller:
        return 'تقييم البائع';
      case RatingType.buyer:
        return 'تقييم المشتري';
      case RatingType.product:
        return 'تقييم المنتج';
    }
  }

  String get ratingDisplayText {
    return '${rating.toStringAsFixed(1)} نجمة';
  }

  List<bool> get starRating {
    List<bool> stars = [];
    for (int i = 1; i <= 5; i++) {
      stars.add(i <= rating.round());
    }
    return stars;
  }

  bool get hasReview {
    return review != null && review!.isNotEmpty;
  }

  String get formattedDate {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 30) {
      return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
    } else if (difference.inDays > 0) {
      return 'منذ ${difference.inDays} يوم';
    } else if (difference.inHours > 0) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inMinutes > 0) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else {
      return 'الآن';
    }
  }

  @override
  String toString() {
    return 'RatingModel(id: $id, fromUser: $fromUserName, toUser: $toUserName, type: $type, rating: $rating)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is RatingModel &&
        other.id == id &&
        other.fromUserId == fromUserId &&
        other.toUserId == toUserId &&
        other.type == type &&
        other.rating == rating;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        fromUserId.hashCode ^
        toUserId.hashCode ^
        type.hashCode ^
        rating.hashCode;
  }
}

// User Rating Summary Model
class UserRatingSummary {
  final String userId;
  final double averageRating;
  final int totalRatings;
  final Map<int, int> ratingDistribution; // star -> count
  final int sellerRatings;
  final int buyerRatings;
  final double sellerAverageRating;
  final double buyerAverageRating;

  UserRatingSummary({
    required this.userId,
    required this.averageRating,
    required this.totalRatings,
    required this.ratingDistribution,
    required this.sellerRatings,
    required this.buyerRatings,
    required this.sellerAverageRating,
    required this.buyerAverageRating,
  });

  factory UserRatingSummary.fromRatings(
      String userId, List<RatingModel> ratings) {
    if (ratings.isEmpty) {
      return UserRatingSummary(
        userId: userId,
        averageRating: 0.0,
        totalRatings: 0,
        ratingDistribution: {},
        sellerRatings: 0,
        buyerRatings: 0,
        sellerAverageRating: 0.0,
        buyerAverageRating: 0.0,
      );
    }

    final totalRatings = ratings.length;
    final averageRating =
        ratings.fold<double>(0, (acc, rating) => acc + rating.rating) /
            totalRatings;

    final ratingDistribution = <int, int>{};
    for (int i = 1; i <= 5; i++) {
      ratingDistribution[i] =
          ratings.where((r) => r.rating.round() == i).length;
    }

    final sellerRatings =
        ratings.where((r) => r.type == RatingType.seller).toList();
    final buyerRatings =
        ratings.where((r) => r.type == RatingType.buyer).toList();

    final sellerAverageRating = sellerRatings.isNotEmpty
        ? sellerRatings.fold<double>(0, (acc, rating) => acc + rating.rating) /
            sellerRatings.length
        : 0.0;

    final buyerAverageRating = buyerRatings.isNotEmpty
        ? buyerRatings.fold<double>(0, (acc, rating) => acc + rating.rating) /
            buyerRatings.length
        : 0.0;

    return UserRatingSummary(
      userId: userId,
      averageRating: averageRating,
      totalRatings: totalRatings,
      ratingDistribution: ratingDistribution,
      sellerRatings: sellerRatings.length,
      buyerRatings: buyerRatings.length,
      sellerAverageRating: sellerAverageRating,
      buyerAverageRating: buyerAverageRating,
    );
  }

  String get averageRatingDisplayText {
    return '${averageRating.toStringAsFixed(1)} نجمة';
  }

  String get totalRatingsDisplayText {
    return '$totalRatings تقييم';
  }

  List<bool> get starRating {
    List<bool> stars = [];
    for (int i = 1; i <= 5; i++) {
      stars.add(i <= averageRating.round());
    }
    return stars;
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'averageRating': averageRating,
      'totalRatings': totalRatings,
      'ratingDistribution': ratingDistribution,
      'sellerRatings': sellerRatings,
      'buyerRatings': buyerRatings,
      'sellerAverageRating': sellerAverageRating,
      'buyerAverageRating': buyerAverageRating,
    };
  }

  factory UserRatingSummary.fromMap(Map<String, dynamic> map) {
    return UserRatingSummary(
      userId: map['userId'] ?? '',
      averageRating: (map['averageRating'] ?? 0.0).toDouble(),
      totalRatings: map['totalRatings'] ?? 0,
      ratingDistribution: Map<int, int>.from(map['ratingDistribution'] ?? {}),
      sellerRatings: map['sellerRatings'] ?? 0,
      buyerRatings: map['buyerRatings'] ?? 0,
      sellerAverageRating: (map['sellerAverageRating'] ?? 0.0).toDouble(),
      buyerAverageRating: (map['buyerAverageRating'] ?? 0.0).toDouble(),
    );
  }
}
