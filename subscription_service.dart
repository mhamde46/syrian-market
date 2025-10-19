import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'subscription_model.dart';

class SubscriptionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _subscriptionsCollection = 'subscriptions';
  final String _plansCollection = 'subscription_plans';

  // Create a new subscription
  Future<String?> createSubscription(SubscriptionModel subscription) async {
    try {
      final docRef = await _firestore
          .collection(_subscriptionsCollection)
          .add(subscription.toMap());

      // Update the subscription with the generated ID
      await docRef.update({'id': docRef.id});

      return docRef.id;
    } catch (e) {
      throw 'حدث خطأ أثناء إنشاء الاشتراك: $e';
    }
  }

  // Get subscription by ID
  Future<SubscriptionModel?> getSubscription(String subscriptionId) async {
    try {
      final doc = await _firestore
          .collection(_subscriptionsCollection)
          .doc(subscriptionId)
          .get();

      if (doc.exists && doc.data() != null) {
        return SubscriptionModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب الاشتراك: $e';
    }
  }

  // Get user's current subscription
  Future<SubscriptionModel?> getUserSubscription(String userId) async {
    try {
      final query = await _firestore
          .collection(_subscriptionsCollection)
          .where('userId', isEqualTo: userId)
          .where('status', isEqualTo: SubscriptionStatus.active.name)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        final subscription = SubscriptionModel.fromMap(query.docs.first.data());

        // Check if subscription is actually active (not expired)
        if (subscription.isActive) {
          return subscription;
        } else {
          // Mark as expired if it's past the end date
          await updateSubscriptionStatus(
              subscription.id, SubscriptionStatus.expired);
          return null;
        }
      }
      return null;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب اشتراك المستخدم: $e';
    }
  }

  // Get user's subscription history
  Future<List<SubscriptionModel>> getUserSubscriptionHistory({
    required String userId,
    int limit = 20,
  }) async {
    try {
      final query = await _firestore
          .collection(_subscriptionsCollection)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return query.docs
          .map((doc) => SubscriptionModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب تاريخ الاشتراكات: $e';
    }
  }

  // Subscribe user to a plan
  Future<SubscriptionModel?> subscribeUserToPlan({
    required String userId,
    required String userName,
    required String planId,
    required BillingCycle billingCycle,
    bool autoRenew = true,
  }) async {
    try {
      return await _firestore.runTransaction((transaction) async {
        // Get the plan details
        final planDoc = await transaction
            .get(_firestore.collection(_plansCollection).doc(planId));
        if (!planDoc.exists) {
          throw 'خطة الاشتراك غير موجودة';
        }

        final plan = SubscriptionPlan.fromMap(planDoc.data()!);
        if (!plan.isActive) {
          throw 'خطة الاشتراك غير نشطة';
        }

        // Cancel any existing active subscription
        final existingSubscription = await getUserSubscription(userId);
        if (existingSubscription != null) {
          await cancelSubscription(
              existingSubscription.id, 'تم الترقية إلى خطة جديدة');
        }

        // Calculate subscription period
        final startDate = DateTime.now();
        DateTime endDate;
        switch (billingCycle) {
          case BillingCycle.monthly:
            endDate = startDate.add(const Duration(days: 30));
            break;
          case BillingCycle.quarterly:
            endDate = startDate.add(const Duration(days: 90));
            break;
          case BillingCycle.yearly:
            endDate = startDate.add(const Duration(days: 365));
            break;
        }

        // Create new subscription
        final subscription = SubscriptionModel(
          id: '', // Will be set by createSubscription
          userId: userId,
          userName: userName,
          planId: planId,
          tier: plan.tier,
          planName: plan.name,
          billingCycle: billingCycle,
          price: plan.getPriceForCycle(billingCycle),
          status: SubscriptionStatus.active,
          startDate: startDate,
          endDate: endDate,
          autoRenew: autoRenew,
          createdAt: DateTime.now(),
        );

        final subscriptionId = await createSubscription(subscription);
        if (subscriptionId != null) {
          return subscription.copyWith(id: subscriptionId);
        }
        return null;
      });
    } catch (e) {
      throw 'حدث خطأ أثناء الاشتراك: $e';
    }
  }

  // Update subscription status
  Future<void> updateSubscriptionStatus(
      String subscriptionId, SubscriptionStatus status) async {
    try {
      final updates = <String, dynamic>{
        'status': status.name,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      };

      if (status == SubscriptionStatus.cancelled) {
        updates['cancelledAt'] = DateTime.now().millisecondsSinceEpoch;
      }

      await _firestore
          .collection(_subscriptionsCollection)
          .doc(subscriptionId)
          .update(updates);
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث حالة الاشتراك: $e';
    }
  }

  // Cancel subscription
  Future<void> cancelSubscription(String subscriptionId, String reason) async {
    try {
      await _firestore
          .collection(_subscriptionsCollection)
          .doc(subscriptionId)
          .update({
        'status': SubscriptionStatus.cancelled.name,
        'cancelledAt': DateTime.now().millisecondsSinceEpoch,
        'cancellationReason': reason,
        'autoRenew': false,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw 'حدث خطأ أثناء إلغاء الاشتراك: $e';
    }
  }

  // Renew subscription
  Future<SubscriptionModel?> renewSubscription(String subscriptionId) async {
    try {
      return await _firestore.runTransaction((transaction) async {
        final subscriptionRef =
            _firestore.collection(_subscriptionsCollection).doc(subscriptionId);
        final subscriptionDoc = await transaction.get(subscriptionRef);

        if (!subscriptionDoc.exists) {
          throw 'الاشتراك غير موجود';
        }

        final subscription = SubscriptionModel.fromMap(subscriptionDoc.data()!);

        if (subscription.status != SubscriptionStatus.active &&
            subscription.status != SubscriptionStatus.expired) {
          throw 'لا يمكن تجديد هذا الاشتراك';
        }

        // Calculate new end date
        DateTime newEndDate;
        switch (subscription.billingCycle) {
          case BillingCycle.monthly:
            newEndDate = subscription.endDate.add(const Duration(days: 30));
            break;
          case BillingCycle.quarterly:
            newEndDate = subscription.endDate.add(const Duration(days: 90));
            break;
          case BillingCycle.yearly:
            newEndDate = subscription.endDate.add(const Duration(days: 365));
            break;
        }

        // Update subscription
        transaction.update(subscriptionRef, {
          'endDate': newEndDate.millisecondsSinceEpoch,
          'status': SubscriptionStatus.active.name,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });

        return subscription.copyWith(
          endDate: newEndDate,
          status: SubscriptionStatus.active,
          updatedAt: DateTime.now(),
        );
      });
    } catch (e) {
      throw 'حدث خطأ أثناء تجديد الاشتراك: $e';
    }
  }

  // Update feature usage
  Future<void> updateFeatureUsage(
      String subscriptionId, String featureId, int usage) async {
    try {
      await _firestore
          .collection(_subscriptionsCollection)
          .doc(subscriptionId)
          .update({
        'featureUsage.$featureId': usage,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث استخدام الميزة: $e';
    }
  }

  // Increment feature usage
  Future<void> incrementFeatureUsage(
      String subscriptionId, String featureId) async {
    try {
      await _firestore
          .collection(_subscriptionsCollection)
          .doc(subscriptionId)
          .update({
        'featureUsage.$featureId': FieldValue.increment(1),
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw 'حدث خطأ أثناء زيادة استخدام الميزة: $e';
    }
  }

  // Check if user can use a feature
  Future<bool> canUseFeature(String userId, String featureId,
      {int? limit}) async {
    try {
      final subscription = await getUserSubscription(userId);
      if (subscription == null) {
        // User has no active subscription, check free plan limits
        final freePlan = DefaultSubscriptionPlans.getDefaultPlans()
            .firstWhere((plan) => plan.tier == SubscriptionTier.free);

        final feature =
            freePlan.features.where((f) => f.id == featureId).firstOrNull;

        if (feature == null || !feature.isEnabled) return false;
        if (feature.limit == null) return true;

        // For free users, we need to check usage differently
        // This would require a separate usage tracking system
        return true; // Simplified for now
      }

      // Get plan details
      final planDoc = await _firestore
          .collection(_plansCollection)
          .doc(subscription.planId)
          .get();
      if (!planDoc.exists) return false;

      final plan = SubscriptionPlan.fromMap(planDoc.data()!);
      final feature = plan.features.where((f) => f.id == featureId).firstOrNull;

      if (feature == null || !feature.isEnabled) return false;
      if (feature.limit == null) return true; // Unlimited

      final currentUsage = subscription.getFeatureUsage(featureId);
      return currentUsage < feature.limit!;
    } catch (e) {
      debugPrint('Error checking feature usage: $e');
      return false;
    }
  }

  // Get subscription plans
  Future<List<SubscriptionPlan>> getSubscriptionPlans() async {
    try {
      final query = await _firestore
          .collection(_plansCollection)
          .where('isActive', isEqualTo: true)
          .orderBy('monthlyPrice')
          .get();

      if (query.docs.isNotEmpty) {
        return query.docs
            .map((doc) => SubscriptionPlan.fromMap(doc.data()))
            .toList();
      } else {
        // Return default plans if none exist in database
        return DefaultSubscriptionPlans.getDefaultPlans();
      }
    } catch (e) {
      // Return default plans on error
      return DefaultSubscriptionPlans.getDefaultPlans();
    }
  }

  // Create or update subscription plan
  Future<void> createOrUpdatePlan(SubscriptionPlan plan) async {
    try {
      await _firestore
          .collection(_plansCollection)
          .doc(plan.id)
          .set(plan.toMap());
    } catch (e) {
      throw 'حدث خطأ أثناء إنشاء/تحديث خطة الاشتراك: $e';
    }
  }

  // Get subscription statistics
  Future<Map<String, dynamic>> getSubscriptionStatistics() async {
    try {
      final query = await _firestore.collection(_subscriptionsCollection).get();

      final subscriptions = query.docs
          .map((doc) => SubscriptionModel.fromMap(doc.data()))
          .toList();

      final totalSubscriptions = subscriptions.length;
      final activeSubscriptions = subscriptions.where((s) => s.isActive).length;
      final expiredSubscriptions =
          subscriptions.where((s) => s.isExpired).length;
      final cancelledSubscriptions = subscriptions
          .where((s) => s.status == SubscriptionStatus.cancelled)
          .length;

      final totalRevenue = subscriptions
          .where((s) => s.status == SubscriptionStatus.active)
          .fold<double>(0, (acc, subscription) => acc + subscription.price);

      final tierDistribution = <SubscriptionTier, int>{};
      for (final tier in SubscriptionTier.values) {
        tierDistribution[tier] =
            subscriptions.where((s) => s.tier == tier).length;
      }

      return {
        'totalSubscriptions': totalSubscriptions,
        'activeSubscriptions': activeSubscriptions,
        'expiredSubscriptions': expiredSubscriptions,
        'cancelledSubscriptions': cancelledSubscriptions,
        'totalRevenue': totalRevenue,
        'tierDistribution': tierDistribution,
        'subscriptions': subscriptions,
      };
    } catch (e) {
      throw 'حدث خطأ أثناء جلب إحصائيات الاشتراكات: $e';
    }
  }

  // Check and update expired subscriptions
  Future<void> checkExpiredSubscriptions() async {
    try {
      final now = DateTime.now();
      final query = _firestore
          .collection(_subscriptionsCollection)
          .where('status', isEqualTo: SubscriptionStatus.active.name)
          .where('endDate', isLessThan: now.millisecondsSinceEpoch);

      final querySnapshot = await query.get();

      final batch = _firestore.batch();

      for (final doc in querySnapshot.docs) {
        final subscription = SubscriptionModel.fromMap(doc.data());

        if (subscription.autoRenew) {
          // Try to auto-renew (this would require payment processing)
          // For now, just mark as expired
          batch.update(doc.reference, {
            'status': SubscriptionStatus.expired.name,
            'updatedAt': now.millisecondsSinceEpoch,
          });
        } else {
          batch.update(doc.reference, {
            'status': SubscriptionStatus.expired.name,
            'updatedAt': now.millisecondsSinceEpoch,
          });
        }
      }

      await batch.commit();
    } catch (e) {
      debugPrint('Error checking expired subscriptions: $e');
    }
  }

  // Get subscription stream for real-time updates
  Stream<SubscriptionModel?> getUserSubscriptionStream(String userId) {
    return _firestore
        .collection(_subscriptionsCollection)
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: SubscriptionStatus.active.name)
        .orderBy('createdAt', descending: true)
        .limit(1)
        .snapshots()
        .map((snapshot) {
      if (snapshot.docs.isNotEmpty) {
        final subscription =
            SubscriptionModel.fromMap(snapshot.docs.first.data());
        return subscription.isActive ? subscription : null;
      }
      return null;
    });
  }

  // Initialize default plans in database
  Future<void> initializeDefaultPlans() async {
    try {
      final defaultPlans = DefaultSubscriptionPlans.getDefaultPlans();

      for (final plan in defaultPlans) {
        await createOrUpdatePlan(plan);
      }
    } catch (e) {
      debugPrint('Error initializing default plans: $e');
    }
  }
}
