import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'level_model.dart';

class LevelService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _userLevelsCollection = 'user_levels';
  final String _experienceTransactionsCollection = 'experience_transactions';

  // Get or create user level
  Future<UserLevelModel> getUserLevel(String userId, String userName) async {
    try {
      final doc =
          await _firestore.collection(_userLevelsCollection).doc(userId).get();

      if (doc.exists && doc.data() != null) {
        return UserLevelModel.fromMap(doc.data()!);
      } else {
        // Create new user level
        final newUserLevel = UserLevelModel(
          id: userId,
          userId: userId,
          userName: userName,
          lastLevelUp: DateTime.now(),
          createdAt: DateTime.now(),
        );

        await _firestore
            .collection(_userLevelsCollection)
            .doc(userId)
            .set(newUserLevel.toMap());
        return newUserLevel;
      }
    } catch (e) {
      throw 'حدث خطأ أثناء جلب مستوى المستخدم: $e';
    }
  }

  // Add experience points
  Future<UserLevelModel> addExperience({
    required String userId,
    required String userName,
    required ExperienceAction action,
    String? description,
    String? relatedId,
    Map<String, dynamic>? additionalInfo,
  }) async {
    try {
      return await _firestore.runTransaction((transaction) async {
        final userLevelRef =
            _firestore.collection(_userLevelsCollection).doc(userId);
        final userLevelDoc = await transaction.get(userLevelRef);

        UserLevelModel userLevel;
        if (userLevelDoc.exists && userLevelDoc.data() != null) {
          userLevel = UserLevelModel.fromMap(userLevelDoc.data()!);
        } else {
          userLevel = UserLevelModel(
            id: userId,
            userId: userId,
            userName: userName,
            lastLevelUp: DateTime.now(),
            createdAt: DateTime.now(),
          );
        }

        // Get experience points for the action
        final experiencePoints = UserLevelModel.getExperienceForAction(action);

        // Skip if no experience points (or negative for certain actions)
        if (experiencePoints <= 0) {
          return userLevel;
        }

        // Create experience transaction
        final experienceTransaction = ExperienceTransaction(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: userId,
          action: action,
          experiencePoints: experiencePoints,
          description: description ?? action.name,
          relatedId: relatedId,
          createdAt: DateTime.now(),
          additionalInfo: additionalInfo,
        );

        // Add experience transaction
        await _firestore
            .collection(_experienceTransactionsCollection)
            .doc(experienceTransaction.id)
            .set(experienceTransaction.toMap());

        // Update user level
        final newTotalExperience = userLevel.totalExperience + experiencePoints;
        final newCurrentLevelExperience =
            userLevel.currentLevelExperience + experiencePoints;

        // Check for level up
        int newLevel = userLevel.currentLevel;
        int remainingExperience = newCurrentLevelExperience;
        int experienceToNextLevel = userLevel.experienceToNextLevel;
        DateTime lastLevelUp = userLevel.lastLevelUp;
        List<LevelReward> newRewards = List.from(userLevel.unclaimedRewards);

        while (remainingExperience >= experienceToNextLevel) {
          remainingExperience -= experienceToNextLevel;
          newLevel++;
          lastLevelUp = DateTime.now();

          // Generate rewards for the new level
          final levelRewards = UserLevelModel.generateLevelRewards(newLevel);
          newRewards.addAll(levelRewards);

          // Calculate experience needed for next level
          experienceToNextLevel =
              UserLevelModel.calculateExperienceForLevel(newLevel + 1);
        }

        // Update achievement counts
        final newAchievementCounts =
            Map<String, int>.from(userLevel.achievementCounts);
        newAchievementCounts[action.name] =
            (newAchievementCounts[action.name] ?? 0) + 1;

        // Create updated user level
        final updatedUserLevel = userLevel.copyWith(
          currentLevel: newLevel,
          totalExperience: newTotalExperience,
          currentLevelExperience: remainingExperience,
          experienceToNextLevel: experienceToNextLevel - remainingExperience,
          levelTier: UserLevelModel.calculateLevelTier(newLevel),
          unclaimedRewards: newRewards,
          achievementCounts: newAchievementCounts,
          lastLevelUp: lastLevelUp,
          updatedAt: DateTime.now(),
        );

        // Save updated user level
        transaction.set(userLevelRef, updatedUserLevel.toMap());

        return updatedUserLevel;
      });
    } catch (e) {
      throw 'حدث خطأ أثناء إضافة نقاط الخبرة: $e';
    }
  }

  // Claim reward
  Future<UserLevelModel> claimReward(String userId, String rewardId) async {
    try {
      return await _firestore.runTransaction((transaction) async {
        final userLevelRef =
            _firestore.collection(_userLevelsCollection).doc(userId);
        final userLevelDoc = await transaction.get(userLevelRef);

        if (!userLevelDoc.exists || userLevelDoc.data() == null) {
          throw 'مستوى المستخدم غير موجود';
        }

        final userLevel = UserLevelModel.fromMap(userLevelDoc.data()!);

        // Find the reward to claim
        final rewardIndex =
            userLevel.unclaimedRewards.indexWhere((r) => r.id == rewardId);
        if (rewardIndex == -1) {
          throw 'المكافأة غير موجودة أو تم استلامها بالفعل';
        }

        final reward = userLevel.unclaimedRewards[rewardIndex];

        // Check if reward is expired
        if (reward.isExpired) {
          throw 'انتهت صلاحية هذه المكافأة';
        }

        // Move reward from unclaimed to claimed
        final newUnclaimedRewards =
            List<LevelReward>.from(userLevel.unclaimedRewards);
        final newClaimedRewards =
            List<LevelReward>.from(userLevel.claimedRewards);

        newUnclaimedRewards.removeAt(rewardIndex);
        newClaimedRewards.add(reward);

        final updatedUserLevel = userLevel.copyWith(
          unclaimedRewards: newUnclaimedRewards,
          claimedRewards: newClaimedRewards,
          updatedAt: DateTime.now(),
        );

        transaction.set(userLevelRef, updatedUserLevel.toMap());

        return updatedUserLevel;
      });
    } catch (e) {
      throw 'حدث خطأ أثناء استلام المكافأة: $e';
    }
  }

  // Get experience transactions for a user
  Future<List<ExperienceTransaction>> getUserExperienceHistory({
    required String userId,
    ExperienceAction? action,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection(_experienceTransactionsCollection)
          .where('userId', isEqualTo: userId);

      if (action != null) {
        query = query.where('action', isEqualTo: action.name);
      }

      query = query.orderBy('createdAt', descending: true);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => ExperienceTransaction.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب تاريخ نقاط الخبرة: $e';
    }
  }

  // Get top users by level
  Future<List<UserLevelModel>> getTopUsersByLevel({int limit = 10}) async {
    try {
      final query = await _firestore
          .collection(_userLevelsCollection)
          .orderBy('currentLevel', descending: true)
          .orderBy('totalExperience', descending: true)
          .limit(limit)
          .get();

      return query.docs
          .map((doc) => UserLevelModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب أفضل المستخدمين: $e';
    }
  }

  // Get users by level tier
  Future<List<UserLevelModel>> getUsersByTier({
    required UserLevel tier,
    int limit = 20,
  }) async {
    try {
      final query = await _firestore
          .collection(_userLevelsCollection)
          .where('levelTier', isEqualTo: tier.name)
          .orderBy('currentLevel', descending: true)
          .orderBy('totalExperience', descending: true)
          .limit(limit)
          .get();

      return query.docs
          .map((doc) => UserLevelModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب المستخدمين حسب المستوى: $e';
    }
  }

  // Get level statistics
  Future<Map<String, dynamic>> getLevelStatistics() async {
    try {
      final query = await _firestore.collection(_userLevelsCollection).get();

      final userLevels =
          query.docs.map((doc) => UserLevelModel.fromMap(doc.data())).toList();

      final totalUsers = userLevels.length;
      final averageLevel = totalUsers > 0
          ? userLevels.fold<int>(0, (acc, user) => acc + user.currentLevel) /
              totalUsers
          : 0.0;

      final tierDistribution = <UserLevel, int>{};
      for (final tier in UserLevel.values) {
        tierDistribution[tier] =
            userLevels.where((u) => u.levelTier == tier).length;
      }

      final totalExperience =
          userLevels.fold<int>(0, (acc, user) => acc + user.totalExperience);
      final totalUnclaimedRewards = userLevels.fold<int>(
          0, (acc, user) => acc + user.unclaimedRewardsCount);

      return {
        'totalUsers': totalUsers,
        'averageLevel': averageLevel,
        'tierDistribution': tierDistribution,
        'totalExperience': totalExperience,
        'totalUnclaimedRewards': totalUnclaimedRewards,
        'topUsers': userLevels.take(10).toList(),
      };
    } catch (e) {
      throw 'حدث خطأ أثناء جلب إحصائيات المستويات: $e';
    }
  }

  // Award experience for successful transaction
  Future<UserLevelModel> awardTransactionExperience({
    required String userId,
    required String userName,
    required bool isSeller,
    required double transactionAmount,
    String? orderId,
    String? productId,
  }) async {
    try {
      // Determine the action based on role
      final action = isSeller
          ? ExperienceAction.productSold
          : ExperienceAction.productBought;

      // Calculate bonus experience based on transaction amount
      final baseExperience = UserLevelModel.getExperienceForAction(action);
      final bonusExperience =
          (transactionAmount / 10000).round(); // 1 point per 10,000 SYP
      final totalExperience = baseExperience + bonusExperience;

      // Create a custom experience transaction with bonus
      return await _firestore.runTransaction((transaction) async {
        final userLevelRef =
            _firestore.collection(_userLevelsCollection).doc(userId);
        final userLevelDoc = await transaction.get(userLevelRef);

        UserLevelModel userLevel;
        if (userLevelDoc.exists && userLevelDoc.data() != null) {
          userLevel = UserLevelModel.fromMap(userLevelDoc.data()!);
        } else {
          userLevel = UserLevelModel(
            id: userId,
            userId: userId,
            userName: userName,
            lastLevelUp: DateTime.now(),
            createdAt: DateTime.now(),
          );
        }

        // Create experience transaction with bonus
        final experienceTransaction = ExperienceTransaction(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          userId: userId,
          action: action,
          experiencePoints: totalExperience,
          description:
              '${action == ExperienceAction.productSold ? 'بيع' : 'شراء'} منتج بقيمة ${transactionAmount.toStringAsFixed(0)} ل.س',
          relatedId: orderId ?? productId,
          createdAt: DateTime.now(),
          additionalInfo: {
            'transactionAmount': transactionAmount,
            'baseExperience': baseExperience,
            'bonusExperience': bonusExperience,
            'isSeller': isSeller,
          },
        );

        // Add experience transaction
        await _firestore
            .collection(_experienceTransactionsCollection)
            .doc(experienceTransaction.id)
            .set(experienceTransaction.toMap());

        // Update user level with the total experience
        final newTotalExperience = userLevel.totalExperience + totalExperience;
        final newCurrentLevelExperience =
            userLevel.currentLevelExperience + totalExperience;

        // Check for level up
        int newLevel = userLevel.currentLevel;
        int remainingExperience = newCurrentLevelExperience;
        int experienceToNextLevel = userLevel.experienceToNextLevel;
        DateTime lastLevelUp = userLevel.lastLevelUp;
        List<LevelReward> newRewards = List.from(userLevel.unclaimedRewards);

        while (remainingExperience >= experienceToNextLevel) {
          remainingExperience -= experienceToNextLevel;
          newLevel++;
          lastLevelUp = DateTime.now();

          // Generate rewards for the new level
          final levelRewards = UserLevelModel.generateLevelRewards(newLevel);
          newRewards.addAll(levelRewards);

          // Calculate experience needed for next level
          experienceToNextLevel =
              UserLevelModel.calculateExperienceForLevel(newLevel + 1);
        }

        // Update achievement counts
        final newAchievementCounts =
            Map<String, int>.from(userLevel.achievementCounts);
        newAchievementCounts[action.name] =
            (newAchievementCounts[action.name] ?? 0) + 1;

        // Create updated user level
        final updatedUserLevel = userLevel.copyWith(
          currentLevel: newLevel,
          totalExperience: newTotalExperience,
          currentLevelExperience: remainingExperience,
          experienceToNextLevel: experienceToNextLevel - remainingExperience,
          levelTier: UserLevelModel.calculateLevelTier(newLevel),
          unclaimedRewards: newRewards,
          achievementCounts: newAchievementCounts,
          lastLevelUp: lastLevelUp,
          updatedAt: DateTime.now(),
        );

        // Save updated user level
        transaction.set(userLevelRef, updatedUserLevel.toMap());

        return updatedUserLevel;
      });
    } catch (e) {
      throw 'حدث خطأ أثناء منح نقاط خبرة المعاملة: $e';
    }
  }

  // Get user level stream for real-time updates
  Stream<UserLevelModel> getUserLevelStream(String userId) {
    return _firestore
        .collection(_userLevelsCollection)
        .doc(userId)
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return UserLevelModel.fromMap(doc.data()!);
      } else {
        // Return default level if not found
        return UserLevelModel(
          id: userId,
          userId: userId,
          userName: '',
          lastLevelUp: DateTime.now(),
          createdAt: DateTime.now(),
        );
      }
    });
  }

  // Clean up expired rewards
  Future<void> cleanupExpiredRewards() async {
    try {
      final query = await _firestore.collection(_userLevelsCollection).get();

      final batch = _firestore.batch();
      final now = DateTime.now();

      for (final doc in query.docs) {
        final userLevel = UserLevelModel.fromMap(doc.data());

        // Filter out expired rewards
        final validRewards = userLevel.unclaimedRewards
            .where((reward) => !reward.isExpired)
            .toList();

        if (validRewards.length != userLevel.unclaimedRewards.length) {
          batch.update(doc.reference, {
            'unclaimedRewards': validRewards.map((r) => r.toMap()).toList(),
            'updatedAt': now.millisecondsSinceEpoch,
          });
        }
      }

      await batch.commit();
    } catch (e) {
      debugPrint('Error cleaning up expired rewards: $e');
    }
  }

  // Reset user level (admin function)
  Future<void> resetUserLevel(String userId) async {
    try {
      await _firestore.collection(_userLevelsCollection).doc(userId).delete();

      // Also delete experience transactions
      final experienceQuery = await _firestore
          .collection(_experienceTransactionsCollection)
          .where('userId', isEqualTo: userId)
          .get();

      final batch = _firestore.batch();
      for (final doc in experienceQuery.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      throw 'حدث خطأ أثناء إعادة تعيين مستوى المستخدم: $e';
    }
  }
}
