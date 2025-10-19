enum SubscriptionTier {
  free,
  basic,
  premium,
  enterprise,
}

enum SubscriptionStatus {
  active,
  expired,
  cancelled,
  suspended,
  pending,
}

enum BillingCycle {
  monthly,
  quarterly,
  yearly,
}

class SubscriptionFeature {
  final String id;
  final String name;
  final String description;
  final bool isEnabled;
  final int? limit; // null = unlimited
  final Map<String, dynamic>? additionalInfo;

  SubscriptionFeature({
    required this.id,
    required this.name,
    required this.description,
    required this.isEnabled,
    this.limit,
    this.additionalInfo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'isEnabled': isEnabled,
      'limit': limit,
      'additionalInfo': additionalInfo,
    };
  }

  factory SubscriptionFeature.fromMap(Map<String, dynamic> map) {
    return SubscriptionFeature(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      isEnabled: map['isEnabled'] ?? false,
      limit: map['limit'],
      additionalInfo: map['additionalInfo'],
    );
  }

  String get limitDisplayText {
    if (limit == null) return 'غير محدود';
    return limit.toString();
  }
}

class SubscriptionPlan {
  final String id;
  final SubscriptionTier tier;
  final String name;
  final String description;
  final double monthlyPrice;
  final double quarterlyPrice;
  final double yearlyPrice;
  final List<SubscriptionFeature> features;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? additionalInfo;

  SubscriptionPlan({
    required this.id,
    required this.tier,
    required this.name,
    required this.description,
    required this.monthlyPrice,
    required this.quarterlyPrice,
    required this.yearlyPrice,
    required this.features,
    this.isActive = true,
    required this.createdAt,
    this.updatedAt,
    this.additionalInfo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tier': tier.name,
      'name': name,
      'description': description,
      'monthlyPrice': monthlyPrice,
      'quarterlyPrice': quarterlyPrice,
      'yearlyPrice': yearlyPrice,
      'features': features.map((f) => f.toMap()).toList(),
      'isActive': isActive,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
      'additionalInfo': additionalInfo,
    };
  }

  factory SubscriptionPlan.fromMap(Map<String, dynamic> map) {
    return SubscriptionPlan(
      id: map['id'] ?? '',
      tier: SubscriptionTier.values.firstWhere(
        (e) => e.name == map['tier'],
        orElse: () => SubscriptionTier.free,
      ),
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      monthlyPrice: (map['monthlyPrice'] ?? 0.0).toDouble(),
      quarterlyPrice: (map['quarterlyPrice'] ?? 0.0).toDouble(),
      yearlyPrice: (map['yearlyPrice'] ?? 0.0).toDouble(),
      features: (map['features'] as List<dynamic>?)
          ?.map((f) => SubscriptionFeature.fromMap(f))
          .toList() ?? [],
      isActive: map['isActive'] ?? true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
      additionalInfo: map['additionalInfo'],
    );
  }

  String get tierDisplayName {
    switch (tier) {
      case SubscriptionTier.free:
        return 'مجاني';
      case SubscriptionTier.basic:
        return 'أساسي';
      case SubscriptionTier.premium:
        return 'مميز';
      case SubscriptionTier.enterprise:
        return 'مؤسسي';
    }
  }

  double getPriceForCycle(BillingCycle cycle) {
    switch (cycle) {
      case BillingCycle.monthly:
        return monthlyPrice;
      case BillingCycle.quarterly:
        return quarterlyPrice;
      case BillingCycle.yearly:
        return yearlyPrice;
    }
  }

  String getFormattedPrice(BillingCycle cycle) {
    final price = getPriceForCycle(cycle);
    return '${price.toStringAsFixed(0)} ل.س';
  }

  double getMonthlySavings(BillingCycle cycle) {
    switch (cycle) {
      case BillingCycle.monthly:
        return 0.0;
      case BillingCycle.quarterly:
        return (monthlyPrice * 3) - quarterlyPrice;
      case BillingCycle.yearly:
        return (monthlyPrice * 12) - yearlyPrice;
    }
  }

  String getSavingsText(BillingCycle cycle) {
    final savings = getMonthlySavings(cycle);
    if (savings <= 0) return '';
    return 'وفر ${savings.toStringAsFixed(0)} ل.س';
  }
}

class SubscriptionModel {
  final String id;
  final String userId;
  final String userName;
  final String planId;
  final SubscriptionTier tier;
  final String planName;
  final BillingCycle billingCycle;
  final double price;
  final SubscriptionStatus status;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? cancelledAt;
  final String? cancellationReason;
  final bool autoRenew;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, int> featureUsage; // feature_id -> usage_count
  final Map<String, dynamic>? additionalInfo;

  SubscriptionModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.planId,
    required this.tier,
    required this.planName,
    required this.billingCycle,
    required this.price,
    this.status = SubscriptionStatus.active,
    required this.startDate,
    required this.endDate,
    this.cancelledAt,
    this.cancellationReason,
    this.autoRenew = true,
    required this.createdAt,
    this.updatedAt,
    this.featureUsage = const {},
    this.additionalInfo,
  });

  // Convert SubscriptionModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'planId': planId,
      'tier': tier.name,
      'planName': planName,
      'billingCycle': billingCycle.name,
      'price': price,
      'status': status.name,
      'startDate': startDate.millisecondsSinceEpoch,
      'endDate': endDate.millisecondsSinceEpoch,
      'cancelledAt': cancelledAt?.millisecondsSinceEpoch,
      'cancellationReason': cancellationReason,
      'autoRenew': autoRenew,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
      'featureUsage': featureUsage,
      'additionalInfo': additionalInfo,
    };
  }

  // Create SubscriptionModel from Firestore Map
  factory SubscriptionModel.fromMap(Map<String, dynamic> map) {
    return SubscriptionModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      planId: map['planId'] ?? '',
      tier: SubscriptionTier.values.firstWhere(
        (e) => e.name == map['tier'],
        orElse: () => SubscriptionTier.free,
      ),
      planName: map['planName'] ?? '',
      billingCycle: BillingCycle.values.firstWhere(
        (e) => e.name == map['billingCycle'],
        orElse: () => BillingCycle.monthly,
      ),
      price: (map['price'] ?? 0.0).toDouble(),
      status: SubscriptionStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => SubscriptionStatus.active,
      ),
      startDate: DateTime.fromMillisecondsSinceEpoch(map['startDate'] ?? 0),
      endDate: DateTime.fromMillisecondsSinceEpoch(map['endDate'] ?? 0),
      cancelledAt: map['cancelledAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['cancelledAt'])
          : null,
      cancellationReason: map['cancellationReason'],
      autoRenew: map['autoRenew'] ?? true,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
      featureUsage: Map<String, int>.from(map['featureUsage'] ?? {}),
      additionalInfo: map['additionalInfo'],
    );
  }

  // Create a copy of SubscriptionModel with updated fields
  SubscriptionModel copyWith({
    String? id,
    String? userId,
    String? userName,
    String? planId,
    SubscriptionTier? tier,
    String? planName,
    BillingCycle? billingCycle,
    double? price,
    SubscriptionStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? cancelledAt,
    String? cancellationReason,
    bool? autoRenew,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, int>? featureUsage,
    Map<String, dynamic>? additionalInfo,
  }) {
    return SubscriptionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      planId: planId ?? this.planId,
      tier: tier ?? this.tier,
      planName: planName ?? this.planName,
      billingCycle: billingCycle ?? this.billingCycle,
      price: price ?? this.price,
      status: status ?? this.status,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      cancelledAt: cancelledAt ?? this.cancelledAt,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      autoRenew: autoRenew ?? this.autoRenew,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      featureUsage: featureUsage ?? this.featureUsage,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  // Helper methods
  String get statusDisplayName {
    switch (status) {
      case SubscriptionStatus.active:
        return 'نشط';
      case SubscriptionStatus.expired:
        return 'منتهي الصلاحية';
      case SubscriptionStatus.cancelled:
        return 'ملغي';
      case SubscriptionStatus.suspended:
        return 'معلق';
      case SubscriptionStatus.pending:
        return 'قيد الانتظار';
    }
  }

  String get tierDisplayName {
    switch (tier) {
      case SubscriptionTier.free:
        return 'مجاني';
      case SubscriptionTier.basic:
        return 'أساسي';
      case SubscriptionTier.premium:
        return 'مميز';
      case SubscriptionTier.enterprise:
        return 'مؤسسي';
    }
  }

  String get billingCycleDisplayName {
    switch (billingCycle) {
      case BillingCycle.monthly:
        return 'شهري';
      case BillingCycle.quarterly:
        return 'ربع سنوي';
      case BillingCycle.yearly:
        return 'سنوي';
    }
  }

  String get formattedPrice => '${price.toStringAsFixed(0)} ل.س';

  bool get isActive => status == SubscriptionStatus.active && DateTime.now().isBefore(endDate);

  bool get isExpired => DateTime.now().isAfter(endDate) || status == SubscriptionStatus.expired;

  bool get isExpiringSoon {
    if (!isActive) return false;
    final daysUntilExpiry = endDate.difference(DateTime.now()).inDays;
    return daysUntilExpiry <= 7;
  }

  Duration get timeRemaining {
    if (isExpired) return Duration.zero;
    return endDate.difference(DateTime.now());
  }

  String get timeRemainingText {
    if (isExpired) return 'منتهي الصلاحية';
    
    final remaining = timeRemaining;
    if (remaining.inDays > 0) {
      return '${remaining.inDays} يوم متبقي';
    } else if (remaining.inHours > 0) {
      return '${remaining.inHours} ساعة متبقية';
    } else {
      return 'أقل من ساعة';
    }
  }

  String get formattedStartDate => '${startDate.day}/${startDate.month}/${startDate.year}';
  String get formattedEndDate => '${endDate.day}/${endDate.month}/${endDate.year}';

  int getFeatureUsage(String featureId) {
    return featureUsage[featureId] ?? 0;
  }

  bool hasReachedFeatureLimit(String featureId, int limit) {
    if (limit == 0) return false; // unlimited
    return getFeatureUsage(featureId) >= limit;
  }

  @override
  String toString() {
    return 'SubscriptionModel(id: $id, userId: $userId, tier: $tier, status: $status, endDate: $endDate)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is SubscriptionModel &&
      other.id == id &&
      other.userId == userId &&
      other.tier == tier &&
      other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      userId.hashCode ^
      tier.hashCode ^
      status.hashCode;
  }
}

// Default subscription plans
class DefaultSubscriptionPlans {
  static List<SubscriptionPlan> getDefaultPlans() {
    return [
      // Free Plan
      SubscriptionPlan(
        id: 'free_plan',
        tier: SubscriptionTier.free,
        name: 'الخطة المجانية',
        description: 'خطة أساسية للمستخدمين الجدد',
        monthlyPrice: 0,
        quarterlyPrice: 0,
        yearlyPrice: 0,
        features: [
          SubscriptionFeature(
            id: 'product_listings',
            name: 'عدد المنتجات',
            description: 'عدد المنتجات التي يمكن إدراجها',
            isEnabled: true,
            limit: 5,
          ),
          SubscriptionFeature(
            id: 'auction_listings',
            name: 'عدد المزادات',
            description: 'عدد المزادات التي يمكن إنشاؤها',
            isEnabled: true,
            limit: 2,
          ),
          SubscriptionFeature(
            id: 'product_images',
            name: 'صور المنتج',
            description: 'عدد الصور لكل منتج',
            isEnabled: true,
            limit: 3,
          ),
          SubscriptionFeature(
            id: 'priority_support',
            name: 'الدعم المميز',
            description: 'دعم فني مميز',
            isEnabled: false,
          ),
        ],
        createdAt: DateTime.now(),
      ),

      // Basic Plan
      SubscriptionPlan(
        id: 'basic_plan',
        tier: SubscriptionTier.basic,
        name: 'الخطة الأساسية',
        description: 'خطة مناسبة للبائعين المبتدئين',
        monthlyPrice: 15000,
        quarterlyPrice: 40000,
        yearlyPrice: 150000,
        features: [
          SubscriptionFeature(
            id: 'product_listings',
            name: 'عدد المنتجات',
            description: 'عدد المنتجات التي يمكن إدراجها',
            isEnabled: true,
            limit: 25,
          ),
          SubscriptionFeature(
            id: 'auction_listings',
            name: 'عدد المزادات',
            description: 'عدد المزادات التي يمكن إنشاؤها',
            isEnabled: true,
            limit: 10,
          ),
          SubscriptionFeature(
            id: 'product_images',
            name: 'صور المنتج',
            description: 'عدد الصور لكل منتج',
            isEnabled: true,
            limit: 8,
          ),
          SubscriptionFeature(
            id: 'analytics',
            name: 'التحليلات الأساسية',
            description: 'تحليلات المبيعات والمشاهدات',
            isEnabled: true,
          ),
          SubscriptionFeature(
            id: 'priority_support',
            name: 'الدعم المميز',
            description: 'دعم فني مميز',
            isEnabled: false,
          ),
        ],
        createdAt: DateTime.now(),
      ),

      // Premium Plan
      SubscriptionPlan(
        id: 'premium_plan',
        tier: SubscriptionTier.premium,
        name: 'الخطة المميزة',
        description: 'خطة متقدمة للبائعين المحترفين',
        monthlyPrice: 35000,
        quarterlyPrice: 95000,
        yearlyPrice: 350000,
        features: [
          SubscriptionFeature(
            id: 'product_listings',
            name: 'عدد المنتجات',
            description: 'عدد المنتجات التي يمكن إدراجها',
            isEnabled: true,
            limit: 100,
          ),
          SubscriptionFeature(
            id: 'auction_listings',
            name: 'عدد المزادات',
            description: 'عدد المزادات التي يمكن إنشاؤها',
            isEnabled: true,
            limit: 50,
          ),
          SubscriptionFeature(
            id: 'product_images',
            name: 'صور المنتج',
            description: 'عدد الصور لكل منتج',
            isEnabled: true,
            limit: 15,
          ),
          SubscriptionFeature(
            id: 'analytics',
            name: 'التحليلات المتقدمة',
            description: 'تحليلات شاملة ومفصلة',
            isEnabled: true,
          ),
          SubscriptionFeature(
            id: 'priority_support',
            name: 'الدعم المميز',
            description: 'دعم فني مميز على مدار الساعة',
            isEnabled: true,
          ),
          SubscriptionFeature(
            id: 'featured_listings',
            name: 'الإعلانات المميزة',
            description: 'إبراز المنتجات في نتائج البحث',
            isEnabled: true,
            limit: 10,
          ),
        ],
        createdAt: DateTime.now(),
      ),
    ];
  }
}

