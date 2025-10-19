enum CouponType {
  percentage,
  fixed,
  freeShipping,
}

enum CouponStatus {
  active,
  expired,
  used,
  disabled,
}

class CouponModel {
  final String id;
  final String code;
  final String title;
  final String description;
  final CouponType type;
  final double value; // percentage (0-100) or fixed amount
  final double? minimumAmount; // minimum purchase amount
  final double? maximumDiscount; // maximum discount for percentage coupons
  final DateTime startDate;
  final DateTime endDate;
  final int? usageLimit; // null = unlimited
  final int usageCount;
  final List<String> applicableCategories; // empty = all categories
  final List<String> applicableProducts; // empty = all products
  final List<String> excludedProducts;
  final String? createdBy; // seller ID who created the coupon
  final CouponStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? additionalInfo;

  CouponModel({
    required this.id,
    required this.code,
    required this.title,
    required this.description,
    required this.type,
    required this.value,
    this.minimumAmount,
    this.maximumDiscount,
    required this.startDate,
    required this.endDate,
    this.usageLimit,
    this.usageCount = 0,
    this.applicableCategories = const [],
    this.applicableProducts = const [],
    this.excludedProducts = const [],
    this.createdBy,
    this.status = CouponStatus.active,
    required this.createdAt,
    this.updatedAt,
    this.additionalInfo,
  });

  // Convert CouponModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code,
      'title': title,
      'description': description,
      'type': type.name,
      'value': value,
      'minimumAmount': minimumAmount,
      'maximumDiscount': maximumDiscount,
      'startDate': startDate.millisecondsSinceEpoch,
      'endDate': endDate.millisecondsSinceEpoch,
      'usageLimit': usageLimit,
      'usageCount': usageCount,
      'applicableCategories': applicableCategories,
      'applicableProducts': applicableProducts,
      'excludedProducts': excludedProducts,
      'createdBy': createdBy,
      'status': status.name,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
      'additionalInfo': additionalInfo,
    };
  }

  // Create CouponModel from Firestore Map
  factory CouponModel.fromMap(Map<String, dynamic> map) {
    return CouponModel(
      id: map['id'] ?? '',
      code: map['code'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      type: CouponType.values.firstWhere(
        (e) => e.name == map['type'],
        orElse: () => CouponType.percentage,
      ),
      value: (map['value'] ?? 0.0).toDouble(),
      minimumAmount: map['minimumAmount']?.toDouble(),
      maximumDiscount: map['maximumDiscount']?.toDouble(),
      startDate: DateTime.fromMillisecondsSinceEpoch(map['startDate'] ?? 0),
      endDate: DateTime.fromMillisecondsSinceEpoch(map['endDate'] ?? 0),
      usageLimit: map['usageLimit'],
      usageCount: map['usageCount'] ?? 0,
      applicableCategories: List<String>.from(map['applicableCategories'] ?? []),
      applicableProducts: List<String>.from(map['applicableProducts'] ?? []),
      excludedProducts: List<String>.from(map['excludedProducts'] ?? []),
      createdBy: map['createdBy'],
      status: CouponStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => CouponStatus.active,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
      additionalInfo: map['additionalInfo'],
    );
  }

  // Create a copy of CouponModel with updated fields
  CouponModel copyWith({
    String? id,
    String? code,
    String? title,
    String? description,
    CouponType? type,
    double? value,
    double? minimumAmount,
    double? maximumDiscount,
    DateTime? startDate,
    DateTime? endDate,
    int? usageLimit,
    int? usageCount,
    List<String>? applicableCategories,
    List<String>? applicableProducts,
    List<String>? excludedProducts,
    String? createdBy,
    CouponStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? additionalInfo,
  }) {
    return CouponModel(
      id: id ?? this.id,
      code: code ?? this.code,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      value: value ?? this.value,
      minimumAmount: minimumAmount ?? this.minimumAmount,
      maximumDiscount: maximumDiscount ?? this.maximumDiscount,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      usageLimit: usageLimit ?? this.usageLimit,
      usageCount: usageCount ?? this.usageCount,
      applicableCategories: applicableCategories ?? this.applicableCategories,
      applicableProducts: applicableProducts ?? this.applicableProducts,
      excludedProducts: excludedProducts ?? this.excludedProducts,
      createdBy: createdBy ?? this.createdBy,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  // Helper methods
  String get typeDisplayName {
    switch (type) {
      case CouponType.percentage:
        return 'خصم نسبي';
      case CouponType.fixed:
        return 'خصم ثابت';
      case CouponType.freeShipping:
        return 'شحن مجاني';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case CouponStatus.active:
        return 'نشط';
      case CouponStatus.expired:
        return 'منتهي الصلاحية';
      case CouponStatus.used:
        return 'مستخدم';
      case CouponStatus.disabled:
        return 'معطل';
    }
  }

  String get valueDisplayText {
    switch (type) {
      case CouponType.percentage:
        return '${value.toStringAsFixed(0)}%';
      case CouponType.fixed:
        return '${value.toStringAsFixed(0)} ل.س';
      case CouponType.freeShipping:
        return 'شحن مجاني';
    }
  }

  String get discountDisplayText {
    switch (type) {
      case CouponType.percentage:
        return 'خصم ${value.toStringAsFixed(0)}%';
      case CouponType.fixed:
        return 'خصم ${value.toStringAsFixed(0)} ل.س';
      case CouponType.freeShipping:
        return 'شحن مجاني';
    }
  }

  bool get isActive {
    final now = DateTime.now();
    return status == CouponStatus.active &&
           now.isAfter(startDate) &&
           now.isBefore(endDate) &&
           (usageLimit == null || usageCount < usageLimit!);
  }

  bool get isExpired {
    return DateTime.now().isAfter(endDate) || status == CouponStatus.expired;
  }

  bool get isUsageLimitReached {
    return usageLimit != null && usageCount >= usageLimit!;
  }

  String get remainingUsageText {
    if (usageLimit == null) return 'غير محدود';
    final remaining = usageLimit! - usageCount;
    return '$remaining استخدام متبقي';
  }

  String get validityPeriodText {
    final now = DateTime.now();
    if (now.isBefore(startDate)) {
      return 'يبدأ في ${_formatDate(startDate)}';
    } else if (now.isAfter(endDate)) {
      return 'انتهى في ${_formatDate(endDate)}';
    } else {
      return 'صالح حتى ${_formatDate(endDate)}';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  // Calculate discount for a given amount
  double calculateDiscount(double amount) {
    if (!isActive) return 0.0;
    if (minimumAmount != null && amount < minimumAmount!) return 0.0;

    switch (type) {
      case CouponType.percentage:
        double discount = amount * (value / 100);
        if (maximumDiscount != null && discount > maximumDiscount!) {
          discount = maximumDiscount!;
        }
        return discount;
      case CouponType.fixed:
        return value > amount ? amount : value;
      case CouponType.freeShipping:
        return 0.0; // Shipping discount handled separately
    }
  }

  // Check if coupon is applicable to a product
  bool isApplicableToProduct(String productId, String category) {
    if (!isActive) return false;
    
    // Check excluded products
    if (excludedProducts.contains(productId)) return false;
    
    // Check applicable products (if specified)
    if (applicableProducts.isNotEmpty && !applicableProducts.contains(productId)) {
      return false;
    }
    
    // Check applicable categories (if specified)
    if (applicableCategories.isNotEmpty && !applicableCategories.contains(category)) {
      return false;
    }
    
    return true;
  }

  @override
  String toString() {
    return 'CouponModel(id: $id, code: $code, type: $type, value: $value, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is CouponModel &&
      other.id == id &&
      other.code == code &&
      other.type == type &&
      other.value == value &&
      other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      code.hashCode ^
      type.hashCode ^
      value.hashCode ^
      status.hashCode;
  }
}

// Coupon Usage Model
class CouponUsageModel {
  final String id;
  final String couponId;
  final String couponCode;
  final String userId;
  final String userName;
  final String? orderId;
  final double originalAmount;
  final double discountAmount;
  final double finalAmount;
  final DateTime usedAt;
  final Map<String, dynamic>? additionalInfo;

  CouponUsageModel({
    required this.id,
    required this.couponId,
    required this.couponCode,
    required this.userId,
    required this.userName,
    this.orderId,
    required this.originalAmount,
    required this.discountAmount,
    required this.finalAmount,
    required this.usedAt,
    this.additionalInfo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'couponId': couponId,
      'couponCode': couponCode,
      'userId': userId,
      'userName': userName,
      'orderId': orderId,
      'originalAmount': originalAmount,
      'discountAmount': discountAmount,
      'finalAmount': finalAmount,
      'usedAt': usedAt.millisecondsSinceEpoch,
      'additionalInfo': additionalInfo,
    };
  }

  factory CouponUsageModel.fromMap(Map<String, dynamic> map) {
    return CouponUsageModel(
      id: map['id'] ?? '',
      couponId: map['couponId'] ?? '',
      couponCode: map['couponCode'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      orderId: map['orderId'],
      originalAmount: (map['originalAmount'] ?? 0.0).toDouble(),
      discountAmount: (map['discountAmount'] ?? 0.0).toDouble(),
      finalAmount: (map['finalAmount'] ?? 0.0).toDouble(),
      usedAt: DateTime.fromMillisecondsSinceEpoch(map['usedAt'] ?? 0),
      additionalInfo: map['additionalInfo'],
    );
  }

  String get formattedOriginalAmount {
    return '${originalAmount.toStringAsFixed(0)} ل.س';
  }

  String get formattedDiscountAmount {
    return '${discountAmount.toStringAsFixed(0)} ل.س';
  }

  String get formattedFinalAmount {
    return '${finalAmount.toStringAsFixed(0)} ل.س';
  }
}

