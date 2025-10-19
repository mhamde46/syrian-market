enum AuctionStatus {
  active,
  ended,
  cancelled,
  pending,
}

class BidModel {
  final String id;
  final String bidderId;
  final String bidderName;
  final double amount;
  final DateTime timestamp;

  BidModel({
    required this.id,
    required this.bidderId,
    required this.bidderName,
    required this.amount,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'bidderId': bidderId,
      'bidderName': bidderName,
      'amount': amount,
      'timestamp': timestamp.millisecondsSinceEpoch,
    };
  }

  factory BidModel.fromMap(Map<String, dynamic> map) {
    return BidModel(
      id: map['id'] ?? '',
      bidderId: map['bidderId'] ?? '',
      bidderName: map['bidderName'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] ?? 0),
    );
  }

  String get formattedAmount {
    return '${amount.toStringAsFixed(0)} ل.س';
  }
}

class AuctionModel {
  final String id;
  final String productId;
  final String productName;
  final String productDescription;
  final List<String> productImages;
  final String category;
  final String sellerId;
  final String sellerName;
  final String sellerCity;
  final double startingPrice;
  final double? reservePrice;
  final double currentBid;
  final int bidCount;
  final DateTime startTime;
  final DateTime endTime;
  final AuctionStatus status;
  final List<BidModel> bids;
  final String? winnerId;
  final String? winnerName;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int viewCount;
  final double bidIncrement;
  final bool autoExtend;
  final Map<String, dynamic>? additionalInfo;

  AuctionModel({
    required this.id,
    required this.productId,
    required this.productName,
    required this.productDescription,
    required this.productImages,
    required this.category,
    required this.sellerId,
    required this.sellerName,
    required this.sellerCity,
    required this.startingPrice,
    this.reservePrice,
    required this.currentBid,
    this.bidCount = 0,
    required this.startTime,
    required this.endTime,
    this.status = AuctionStatus.pending,
    this.bids = const [],
    this.winnerId,
    this.winnerName,
    required this.createdAt,
    this.updatedAt,
    this.viewCount = 0,
    this.bidIncrement = 1000,
    this.autoExtend = true,
    this.additionalInfo,
  });

  // Convert AuctionModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'productDescription': productDescription,
      'productImages': productImages,
      'category': category,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerCity': sellerCity,
      'startingPrice': startingPrice,
      'reservePrice': reservePrice,
      'currentBid': currentBid,
      'bidCount': bidCount,
      'startTime': startTime.millisecondsSinceEpoch,
      'endTime': endTime.millisecondsSinceEpoch,
      'status': status.name,
      'bids': bids.map((bid) => bid.toMap()).toList(),
      'winnerId': winnerId,
      'winnerName': winnerName,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
      'viewCount': viewCount,
      'bidIncrement': bidIncrement,
      'autoExtend': autoExtend,
      'additionalInfo': additionalInfo,
    };
  }

  // Create AuctionModel from Firestore Map
  factory AuctionModel.fromMap(Map<String, dynamic> map) {
    return AuctionModel(
      id: map['id'] ?? '',
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productDescription: map['productDescription'] ?? '',
      productImages: List<String>.from(map['productImages'] ?? []),
      category: map['category'] ?? '',
      sellerId: map['sellerId'] ?? '',
      sellerName: map['sellerName'] ?? '',
      sellerCity: map['sellerCity'] ?? '',
      startingPrice: (map['startingPrice'] ?? 0.0).toDouble(),
      reservePrice: map['reservePrice']?.toDouble(),
      currentBid: (map['currentBid'] ?? 0.0).toDouble(),
      bidCount: map['bidCount'] ?? 0,
      startTime: DateTime.fromMillisecondsSinceEpoch(map['startTime'] ?? 0),
      endTime: DateTime.fromMillisecondsSinceEpoch(map['endTime'] ?? 0),
      status: AuctionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => AuctionStatus.pending,
      ),
      bids: (map['bids'] as List<dynamic>?)
          ?.map((bidMap) => BidModel.fromMap(bidMap))
          .toList() ?? [],
      winnerId: map['winnerId'],
      winnerName: map['winnerName'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
      viewCount: map['viewCount'] ?? 0,
      bidIncrement: (map['bidIncrement'] ?? 1000.0).toDouble(),
      autoExtend: map['autoExtend'] ?? true,
      additionalInfo: map['additionalInfo'],
    );
  }

  // Create a copy of AuctionModel with updated fields
  AuctionModel copyWith({
    String? id,
    String? productId,
    String? productName,
    String? productDescription,
    List<String>? productImages,
    String? category,
    String? sellerId,
    String? sellerName,
    String? sellerCity,
    double? startingPrice,
    double? reservePrice,
    double? currentBid,
    int? bidCount,
    DateTime? startTime,
    DateTime? endTime,
    AuctionStatus? status,
    List<BidModel>? bids,
    String? winnerId,
    String? winnerName,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? viewCount,
    double? bidIncrement,
    bool? autoExtend,
    Map<String, dynamic>? additionalInfo,
  }) {
    return AuctionModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      productDescription: productDescription ?? this.productDescription,
      productImages: productImages ?? this.productImages,
      category: category ?? this.category,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      sellerCity: sellerCity ?? this.sellerCity,
      startingPrice: startingPrice ?? this.startingPrice,
      reservePrice: reservePrice ?? this.reservePrice,
      currentBid: currentBid ?? this.currentBid,
      bidCount: bidCount ?? this.bidCount,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      bids: bids ?? this.bids,
      winnerId: winnerId ?? this.winnerId,
      winnerName: winnerName ?? this.winnerName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      viewCount: viewCount ?? this.viewCount,
      bidIncrement: bidIncrement ?? this.bidIncrement,
      autoExtend: autoExtend ?? this.autoExtend,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  // Helper methods
  String get statusDisplayName {
    switch (status) {
      case AuctionStatus.active:
        return 'نشط';
      case AuctionStatus.ended:
        return 'منتهي';
      case AuctionStatus.cancelled:
        return 'ملغي';
      case AuctionStatus.pending:
        return 'قيد الانتظار';
    }
  }

  String get formattedCurrentBid {
    return '${currentBid.toStringAsFixed(0)} ل.س';
  }

  String get formattedStartingPrice {
    return '${startingPrice.toStringAsFixed(0)} ل.س';
  }

  String get mainImageUrl {
    return productImages.isNotEmpty ? productImages.first : '';
  }

  bool get hasImages {
    return productImages.isNotEmpty;
  }

  bool get isActive {
    return status == AuctionStatus.active && 
           DateTime.now().isBefore(endTime) && 
           DateTime.now().isAfter(startTime);
  }

  bool get hasEnded {
    return status == AuctionStatus.ended || DateTime.now().isAfter(endTime);
  }

  bool get hasStarted {
    return DateTime.now().isAfter(startTime);
  }

  Duration get timeRemaining {
    if (hasEnded) return Duration.zero;
    return endTime.difference(DateTime.now());
  }

  String get timeRemainingFormatted {
    if (hasEnded) return 'انتهى';
    
    final remaining = timeRemaining;
    if (remaining.inDays > 0) {
      return '${remaining.inDays} يوم و ${remaining.inHours % 24} ساعة';
    } else if (remaining.inHours > 0) {
      return '${remaining.inHours} ساعة و ${remaining.inMinutes % 60} دقيقة';
    } else if (remaining.inMinutes > 0) {
      return '${remaining.inMinutes} دقيقة';
    } else {
      return 'أقل من دقيقة';
    }
  }

  double get minimumBid {
    return currentBid + bidIncrement;
  }

  String get formattedMinimumBid {
    return '${minimumBid.toStringAsFixed(0)} ل.س';
  }

  BidModel? get highestBid {
    if (bids.isEmpty) return null;
    return bids.reduce((a, b) => a.amount > b.amount ? a : b);
  }

  bool get hasReservePrice {
    return reservePrice != null && reservePrice! > 0;
  }

  bool get reservePriceMet {
    return !hasReservePrice || currentBid >= reservePrice!;
  }

  @override
  String toString() {
    return 'AuctionModel(id: $id, productName: $productName, currentBid: $currentBid, status: $status, endTime: $endTime)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is AuctionModel &&
      other.id == id &&
      other.productId == productId &&
      other.currentBid == currentBid &&
      other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      productId.hashCode ^
      currentBid.hashCode ^
      status.hashCode;
  }
}

