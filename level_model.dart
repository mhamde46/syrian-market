enum UserLevel {
  newbie,      // Level 1-5
  bronze,      // Level 6-15
  silver,      // Level 16-30
  gold,        // Level 31-50
  platinum,    // Level 51-75
  diamond,     // Level 76-100
  master,      // Level 101+
}

enum ExperienceAction {
  productSold,
  productBought,
  auctionWon,
  auctionCreated,
  positiveRating,
  negativeRating,
  profileCompleted,
  firstSale,
  firstPurchase,
  referralBonus,
  dailyLogin,
  weeklyActive,
  monthlyActive,
}

class LevelReward {
  final String id;
  final String name;
  final String description;
  final String type; // 'coupon', 'feature', 'badge', 'discount'
  final Map<String, dynamic> rewardData;
  final DateTime? expiresAt;

  LevelReward({
    required this.id,
    required this.name,
    required this.description,
    required this.type,
    required this.rewardData,
    this.expiresAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'type': type,
      'rewardData': rewardData,
      'expiresAt': expiresAt?.millisecondsSinceEpoch,
    };
  }

  factory LevelReward.fromMap(Map<String, dynamic> map) {
    return LevelReward(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      type: map['type'] ?? '',
      rewardData: Map<String, dynamic>.from(map['rewardData'] ?? {}),
      expiresAt: map['expiresAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['expiresAt'])
          : null,
    );
  }

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().isAfter(expiresAt!);
  }
}

class ExperienceTransaction {
  final String id;
  final String userId;
  final ExperienceAction action;
  final int experiencePoints;
  final String description;
  final String? relatedId; // product_id, auction_id, order_id, etc.
  final DateTime createdAt;
  final Map<String, dynamic>? additionalInfo;

  ExperienceTransaction({
    required this.id,
    required this.userId,
    required this.action,
    required this.experiencePoints,
    required this.description,
    this.relatedId,
    required this.createdAt,
    this.additionalInfo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'action': action.name,
      'experiencePoints': experiencePoints,
      'description': description,
      'relatedId': relatedId,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'additionalInfo': additionalInfo,
    };
  }

  factory ExperienceTransaction.fromMap(Map<String, dynamic> map) {
    return ExperienceTransaction(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      action: ExperienceAction.values.firstWhere(
        (e) => e.name == map['action'],
        orElse: () => ExperienceAction.dailyLogin,
      ),
      experiencePoints: map['experiencePoints'] ?? 0,
      description: map['description'] ?? '',
      relatedId: map['relatedId'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      additionalInfo: map['additionalInfo'],
    );
  }

  String get actionDisplayName {
    switch (action) {
      case ExperienceAction.productSold:
        return 'بيع منتج';
      case ExperienceAction.productBought:
        return 'شراء منتج';
      case ExperienceAction.auctionWon:
        return 'ربح مزاد';
      case ExperienceAction.auctionCreated:
        return 'إنشاء مزاد';
      case ExperienceAction.positiveRating:
        return 'تقييم إيجابي';
      case ExperienceAction.negativeRating:
        return 'تقييم سلبي';
      case ExperienceAction.profileCompleted:
        return 'إكمال الملف الشخصي';
      case ExperienceAction.firstSale:
        return 'أول عملية بيع';
      case ExperienceAction.firstPurchase:
        return 'أول عملية شراء';
      case ExperienceAction.referralBonus:
        return 'مكافأة الإحالة';
      case ExperienceAction.dailyLogin:
        return 'تسجيل دخول يومي';
      case ExperienceAction.weeklyActive:
        return 'نشاط أسبوعي';
      case ExperienceAction.monthlyActive:
        return 'نشاط شهري';
    }
  }

  String get formattedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }
}

class UserLevelModel {
  final String id;
  final String userId;
  final String userName;
  final int currentLevel;
  final int totalExperience;
  final int currentLevelExperience;
  final int experienceToNextLevel;
  final UserLevel levelTier;
  final List<LevelReward> unclaimedRewards;
  final List<LevelReward> claimedRewards;
  final Map<String, int> achievementCounts; // action -> count
  final DateTime lastLevelUp;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? additionalInfo;

  UserLevelModel({
    required this.id,
    required this.userId,
    required this.userName,
    this.currentLevel = 1,
    this.totalExperience = 0,
    this.currentLevelExperience = 0,
    this.experienceToNextLevel = 100,
    this.levelTier = UserLevel.newbie,
    this.unclaimedRewards = const [],
    this.claimedRewards = const [],
    this.achievementCounts = const {},
    required this.lastLevelUp,
    required this.createdAt,
    this.updatedAt,
    this.additionalInfo,
  });

  // Convert UserLevelModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'userName': userName,
      'currentLevel': currentLevel,
      'totalExperience': totalExperience,
      'currentLevelExperience': currentLevelExperience,
      'experienceToNextLevel': experienceToNextLevel,
      'levelTier': levelTier.name,
      'unclaimedRewards': unclaimedRewards.map((r) => r.toMap()).toList(),
      'claimedRewards': claimedRewards.map((r) => r.toMap()).toList(),
      'achievementCounts': achievementCounts,
      'lastLevelUp': lastLevelUp.millisecondsSinceEpoch,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
      'additionalInfo': additionalInfo,
    };
  }

  // Create UserLevelModel from Firestore Map
  factory UserLevelModel.fromMap(Map<String, dynamic> map) {
    return UserLevelModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      currentLevel: map['currentLevel'] ?? 1,
      totalExperience: map['totalExperience'] ?? 0,
      currentLevelExperience: map['currentLevelExperience'] ?? 0,
      experienceToNextLevel: map['experienceToNextLevel'] ?? 100,
      levelTier: UserLevel.values.firstWhere(
        (e) => e.name == map['levelTier'],
        orElse: () => UserLevel.newbie,
      ),
      unclaimedRewards: (map['unclaimedRewards'] as List<dynamic>?)
          ?.map((r) => LevelReward.fromMap(r))
          .toList() ?? [],
      claimedRewards: (map['claimedRewards'] as List<dynamic>?)
          ?.map((r) => LevelReward.fromMap(r))
          .toList() ?? [],
      achievementCounts: Map<String, int>.from(map['achievementCounts'] ?? {}),
      lastLevelUp: DateTime.fromMillisecondsSinceEpoch(map['lastLevelUp'] ?? 0),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
      additionalInfo: map['additionalInfo'],
    );
  }

  // Create a copy of UserLevelModel with updated fields
  UserLevelModel copyWith({
    String? id,
    String? userId,
    String? userName,
    int? currentLevel,
    int? totalExperience,
    int? currentLevelExperience,
    int? experienceToNextLevel,
    UserLevel? levelTier,
    List<LevelReward>? unclaimedRewards,
    List<LevelReward>? claimedRewards,
    Map<String, int>? achievementCounts,
    DateTime? lastLevelUp,
    DateTime? createdAt,
    DateTime? updatedAt,
    Map<String, dynamic>? additionalInfo,
  }) {
    return UserLevelModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      userName: userName ?? this.userName,
      currentLevel: currentLevel ?? this.currentLevel,
      totalExperience: totalExperience ?? this.totalExperience,
      currentLevelExperience: currentLevelExperience ?? this.currentLevelExperience,
      experienceToNextLevel: experienceToNextLevel ?? this.experienceToNextLevel,
      levelTier: levelTier ?? this.levelTier,
      unclaimedRewards: unclaimedRewards ?? this.unclaimedRewards,
      claimedRewards: claimedRewards ?? this.claimedRewards,
      achievementCounts: achievementCounts ?? this.achievementCounts,
      lastLevelUp: lastLevelUp ?? this.lastLevelUp,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  // Helper methods
  String get levelTierDisplayName {
    switch (levelTier) {
      case UserLevel.newbie:
        return 'مبتدئ';
      case UserLevel.bronze:
        return 'برونزي';
      case UserLevel.silver:
        return 'فضي';
      case UserLevel.gold:
        return 'ذهبي';
      case UserLevel.platinum:
        return 'بلاتيني';
      case UserLevel.diamond:
        return 'ماسي';
      case UserLevel.master:
        return 'خبير';
    }
  }

  String get levelDisplayText => 'المستوى $currentLevel';

  double get progressToNextLevel {
    if (experienceToNextLevel == 0) return 1.0;
    return currentLevelExperience / (currentLevelExperience + experienceToNextLevel);
  }

  String get progressPercentage {
    return '${(progressToNextLevel * 100).toStringAsFixed(0)}%';
  }

  int getAchievementCount(ExperienceAction action) {
    return achievementCounts[action.name] ?? 0;
  }

  bool get hasUnclaimedRewards => unclaimedRewards.isNotEmpty;

  int get unclaimedRewardsCount => unclaimedRewards.length;

  // Calculate level tier based on current level
  static UserLevel calculateLevelTier(int level) {
    if (level <= 5) return UserLevel.newbie;
    if (level <= 15) return UserLevel.bronze;
    if (level <= 30) return UserLevel.silver;
    if (level <= 50) return UserLevel.gold;
    if (level <= 75) return UserLevel.platinum;
    if (level <= 100) return UserLevel.diamond;
    return UserLevel.master;
  }

  // Calculate experience required for a specific level
  static int calculateExperienceForLevel(int level) {
    // Experience formula: base * level^1.5
    const int baseExperience = 100;
    return (baseExperience * (level * level * level / 100)).round();
  }

  // Calculate total experience required to reach a level
  static int calculateTotalExperienceForLevel(int level) {
    int total = 0;
    for (int i = 1; i < level; i++) {
      total += calculateExperienceForLevel(i);
    }
    return total;
  }

  // Get experience points for different actions
  static int getExperienceForAction(ExperienceAction action) {
    switch (action) {
      case ExperienceAction.productSold:
        return 50;
      case ExperienceAction.productBought:
        return 20;
      case ExperienceAction.auctionWon:
        return 75;
      case ExperienceAction.auctionCreated:
        return 30;
      case ExperienceAction.positiveRating:
        return 25;
      case ExperienceAction.negativeRating:
        return -15;
      case ExperienceAction.profileCompleted:
        return 100;
      case ExperienceAction.firstSale:
        return 200;
      case ExperienceAction.firstPurchase:
        return 100;
      case ExperienceAction.referralBonus:
        return 150;
      case ExperienceAction.dailyLogin:
        return 5;
      case ExperienceAction.weeklyActive:
        return 50;
      case ExperienceAction.monthlyActive:
        return 200;
    }
  }

  // Generate rewards for reaching a new level
  static List<LevelReward> generateLevelRewards(int level) {
    List<LevelReward> rewards = [];

    // Every 5 levels: discount coupon
    if (level % 5 == 0) {
      rewards.add(LevelReward(
        id: 'level_${level}_discount',
        name: 'قسيمة خصم ${level * 2}%',
        description: 'خصم ${level * 2}% على المشتريات التالية',
        type: 'coupon',
        rewardData: {
          'discountPercentage': level * 2,
          'validDays': 30,
        },
        expiresAt: DateTime.now().add(const Duration(days: 30)),
      ));
    }

    // Every 10 levels: feature unlock
    if (level % 10 == 0) {
      rewards.add(LevelReward(
        id: 'level_${level}_feature',
        name: 'ميزة مميزة',
        description: 'فتح ميزة جديدة في التطبيق',
        type: 'feature',
        rewardData: {
          'featureId': 'premium_listing_$level',
          'duration': 30,
        },
      ));
    }

    // Special milestone rewards
    switch (level) {
      case 10:
        rewards.add(LevelReward(
          id: 'bronze_badge',
          name: 'شارة برونزية',
          description: 'تهانينا! لقد وصلت إلى المستوى البرونزي',
          type: 'badge',
          rewardData: {'badgeId': 'bronze_level'},
        ));
        break;
      case 25:
        rewards.add(LevelReward(
          id: 'silver_badge',
          name: 'شارة فضية',
          description: 'تهانينا! لقد وصلت إلى المستوى الفضي',
          type: 'badge',
          rewardData: {'badgeId': 'silver_level'},
        ));
        break;
      case 50:
        rewards.add(LevelReward(
          id: 'gold_badge',
          name: 'شارة ذهبية',
          description: 'تهانينا! لقد وصلت إلى المستوى الذهبي',
          type: 'badge',
          rewardData: {'badgeId': 'gold_level'},
        ));
        break;
    }

    return rewards;
  }

  @override
  String toString() {
    return 'UserLevelModel(userId: $userId, level: $currentLevel, tier: $levelTier, experience: $totalExperience)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
  
    return other is UserLevelModel &&
      other.id == id &&
      other.userId == userId &&
      other.currentLevel == currentLevel &&
      other.totalExperience == totalExperience;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      userId.hashCode ^
      currentLevel.hashCode ^
      totalExperience.hashCode;
  }
}

