import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'coupon_model.dart';

class CouponService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _couponsCollection = 'coupons';
  final String _couponUsageCollection = 'coupon_usage';

  // Create a new coupon
  Future<String?> createCoupon(CouponModel coupon) async {
    try {
      // Check if coupon code already exists
      final existingCoupon = await getCouponByCode(coupon.code);
      if (existingCoupon != null) {
        throw 'رمز القسيمة موجود بالفعل';
      }

      final docRef =
          await _firestore.collection(_couponsCollection).add(coupon.toMap());

      // Update the coupon with the generated ID
      await docRef.update({'id': docRef.id});

      return docRef.id;
    } catch (e) {
      throw 'حدث خطأ أثناء إنشاء القسيمة: $e';
    }
  }

  // Get coupon by ID
  Future<CouponModel?> getCoupon(String couponId) async {
    try {
      final doc =
          await _firestore.collection(_couponsCollection).doc(couponId).get();

      if (doc.exists && doc.data() != null) {
        return CouponModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب القسيمة: $e';
    }
  }

  // Get coupon by code
  Future<CouponModel?> getCouponByCode(String code) async {
    try {
      final query = await _firestore
          .collection(_couponsCollection)
          .where('code', isEqualTo: code.toUpperCase())
          .limit(1)
          .get();

      if (query.docs.isNotEmpty) {
        return CouponModel.fromMap(query.docs.first.data());
      }
      return null;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب القسيمة: $e';
    }
  }

  // Get all coupons with optional filters
  Future<List<CouponModel>> getCoupons({
    CouponStatus? status,
    CouponType? type,
    String? createdBy,
    bool activeOnly = false,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore.collection(_couponsCollection);

      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      if (type != null) {
        query = query.where('type', isEqualTo: type.name);
      }

      if (createdBy != null) {
        query = query.where('createdBy', isEqualTo: createdBy);
      }

      if (activeOnly) {
        final now = DateTime.now().millisecondsSinceEpoch;
        query = query
            .where('status', isEqualTo: CouponStatus.active.name)
            .where('startDate', isLessThanOrEqualTo: now)
            .where('endDate', isGreaterThan: now);
      }

      query = query.orderBy('createdAt', descending: true);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final querySnapshot = await query.get();

      List<CouponModel> coupons = querySnapshot.docs
          .map((doc) =>
              CouponModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();

      // Additional filtering for active coupons (usage limit check)
      if (activeOnly) {
        coupons = coupons.where((coupon) => coupon.isActive).toList();
      }

      return coupons;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب القسائم: $e';
    }
  }

  // Get active coupons
  Future<List<CouponModel>> getActiveCoupons({int limit = 20}) async {
    return getCoupons(activeOnly: true, limit: limit);
  }

  // Get coupons created by a specific user/seller
  Future<List<CouponModel>> getUserCoupons(String userId,
      {int limit = 20}) async {
    return getCoupons(createdBy: userId, limit: limit);
  }

  // Validate and apply coupon
  Future<Map<String, dynamic>> validateAndApplyCoupon({
    required String couponCode,
    required String userId,
    required double amount,
    required List<Map<String, dynamic>> items, // [{productId, category, price}]
  }) async {
    try {
      final coupon = await getCouponByCode(couponCode);

      if (coupon == null) {
        throw 'القسيمة غير موجودة';
      }

      if (!coupon.isActive) {
        if (coupon.isExpired) {
          throw 'القسيمة منتهية الصلاحية';
        } else if (coupon.isUsageLimitReached) {
          throw 'تم استنفاد عدد مرات استخدام القسيمة';
        } else {
          throw 'القسيمة غير نشطة';
        }
      }

      // Check minimum amount
      if (coupon.minimumAmount != null && amount < coupon.minimumAmount!) {
        throw 'الحد الأدنى للطلب هو ${coupon.minimumAmount!.toStringAsFixed(0)} ل.س';
      }

      // Check if coupon is applicable to the items
      bool hasApplicableItems = false;
      double applicableAmount = 0.0;

      for (final item in items) {
        final productId = item['productId'] as String;
        final category = item['category'] as String;
        final price = (item['price'] as num).toDouble();

        if (coupon.isApplicableToProduct(productId, category)) {
          hasApplicableItems = true;
          applicableAmount += price;
        }
      }

      if (!hasApplicableItems) {
        throw 'القسيمة غير قابلة للتطبيق على المنتجات المحددة';
      }

      // Calculate discount
      double discountAmount = coupon.calculateDiscount(applicableAmount);
      double finalAmount = amount - discountAmount;

      return {
        'valid': true,
        'coupon': coupon,
        'discountAmount': discountAmount,
        'finalAmount': finalAmount,
        'applicableAmount': applicableAmount,
      };
    } catch (e) {
      return {
        'valid': false,
        'error': e.toString(),
      };
    }
  }

  // Use coupon (record usage)
  Future<bool> useCoupon({
    required String couponId,
    required String userId,
    required String userName,
    String? orderId,
    required double originalAmount,
    required double discountAmount,
    required double finalAmount,
  }) async {
    try {
      return await _firestore.runTransaction((transaction) async {
        // Get current coupon data
        final couponRef =
            _firestore.collection(_couponsCollection).doc(couponId);
        final couponDoc = await transaction.get(couponRef);

        if (!couponDoc.exists) {
          throw 'القسيمة غير موجودة';
        }

        final coupon = CouponModel.fromMap(couponDoc.data()!);

        // Validate coupon can still be used
        if (!coupon.isActive) {
          throw 'القسيمة غير نشطة';
        }

        // Record usage
        final usageRef = _firestore.collection(_couponUsageCollection).doc();
        final usage = CouponUsageModel(
          id: usageRef.id,
          couponId: couponId,
          couponCode: coupon.code,
          userId: userId,
          userName: userName,
          orderId: orderId,
          originalAmount: originalAmount,
          discountAmount: discountAmount,
          finalAmount: finalAmount,
          usedAt: DateTime.now(),
        );

        transaction.set(usageRef, usage.toMap());

        // Update coupon usage count
        transaction.update(couponRef, {
          'usageCount': coupon.usageCount + 1,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });

        // Check if usage limit reached and update status
        if (coupon.usageLimit != null &&
            coupon.usageCount + 1 >= coupon.usageLimit!) {
          transaction.update(couponRef, {
            'status': CouponStatus.used.name,
          });
        }

        return true;
      });
    } catch (e) {
      throw 'حدث خطأ أثناء استخدام القسيمة: $e';
    }
  }

  // Update coupon
  Future<void> updateCoupon(
      String couponId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
      await _firestore
          .collection(_couponsCollection)
          .doc(couponId)
          .update(updates);
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث القسيمة: $e';
    }
  }

  // Disable coupon
  Future<void> disableCoupon(String couponId) async {
    await updateCoupon(couponId, {'status': CouponStatus.disabled.name});
  }

  // Enable coupon
  Future<void> enableCoupon(String couponId) async {
    await updateCoupon(couponId, {'status': CouponStatus.active.name});
  }

  // Delete coupon
  Future<void> deleteCoupon(String couponId) async {
    try {
      await _firestore.collection(_couponsCollection).doc(couponId).delete();
    } catch (e) {
      throw 'حدث خطأ أثناء حذف القسيمة: $e';
    }
  }

  // Get coupon usage history
  Future<List<CouponUsageModel>> getCouponUsage({
    String? couponId,
    String? userId,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore.collection(_couponUsageCollection);

      if (couponId != null) {
        query = query.where('couponId', isEqualTo: couponId);
      }

      if (userId != null) {
        query = query.where('userId', isEqualTo: userId);
      }

      query = query.orderBy('usedAt', descending: true).limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => CouponUsageModel.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب تاريخ استخدام القسائم: $e';
    }
  }

  // Get user's used coupons
  Future<List<CouponUsageModel>> getUserCouponUsage(String userId,
      {int limit = 20}) async {
    return getCouponUsage(userId: userId, limit: limit);
  }

  // Get coupon statistics
  Future<Map<String, dynamic>> getCouponStatistics(String couponId) async {
    try {
      final coupon = await getCoupon(couponId);
      if (coupon == null) {
        throw 'القسيمة غير موجودة';
      }

      final usageHistory =
          await getCouponUsage(couponId: couponId, limit: 1000);

      final totalUsage = usageHistory.length;
      final totalDiscount = usageHistory.fold<double>(
          0, (acc, usage) => acc + usage.discountAmount);
      final totalSavings = usageHistory.fold<double>(
          0, (acc, usage) => acc + usage.discountAmount);

      return {
        'coupon': coupon,
        'totalUsage': totalUsage,
        'remainingUsage':
            coupon.usageLimit != null ? coupon.usageLimit! - totalUsage : null,
        'totalDiscount': totalDiscount,
        'totalSavings': totalSavings,
        'averageDiscount': totalUsage > 0 ? totalDiscount / totalUsage : 0.0,
        'usageHistory': usageHistory,
      };
    } catch (e) {
      throw 'حدث خطأ أثناء جلب إحصائيات القسيمة: $e';
    }
  }

  // Search coupons
  Future<List<CouponModel>> searchCoupons({
    required String searchTerm,
    CouponType? type,
    CouponStatus? status,
    bool activeOnly = false,
    int limit = 20,
  }) async {
    try {
      List<CouponModel> coupons = await getCoupons(
        type: type,
        status: status,
        activeOnly: activeOnly,
        limit: limit,
      );

      // Filter by search term (client-side filtering)
      if (searchTerm.isNotEmpty) {
        final searchTermLower = searchTerm.toLowerCase();
        coupons = coupons.where((coupon) {
          return coupon.code.toLowerCase().contains(searchTermLower) ||
              coupon.title.toLowerCase().contains(searchTermLower) ||
              coupon.description.toLowerCase().contains(searchTermLower);
        }).toList();
      }

      return coupons;
    } catch (e) {
      throw 'حدث خطأ أثناء البحث في القسائم: $e';
    }
  }

  // Get coupons stream for real-time updates
  Stream<List<CouponModel>> getCouponsStream({
    CouponStatus? status,
    CouponType? type,
    String? createdBy,
    bool activeOnly = false,
    int limit = 20,
  }) {
    Query query = _firestore.collection(_couponsCollection);

    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    if (type != null) {
      query = query.where('type', isEqualTo: type.name);
    }

    if (createdBy != null) {
      query = query.where('createdBy', isEqualTo: createdBy);
    }

    if (activeOnly) {
      final now = DateTime.now().millisecondsSinceEpoch;
      query = query
          .where('status', isEqualTo: CouponStatus.active.name)
          .where('startDate', isLessThanOrEqualTo: now)
          .where('endDate', isGreaterThan: now);
    }

    query = query.orderBy('createdAt', descending: true).limit(limit);

    return query.snapshots().map((snapshot) {
      List<CouponModel> coupons = snapshot.docs
          .map((doc) =>
              CouponModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();

      // Additional filtering for active coupons (usage limit check)
      if (activeOnly) {
        coupons = coupons.where((coupon) => coupon.isActive).toList();
      }

      return coupons;
    });
  }

  // Check and update expired coupons (should be called periodically)
  Future<void> checkExpiredCoupons() async {
    try {
      final now = DateTime.now();
      final query = _firestore
          .collection(_couponsCollection)
          .where('status', isEqualTo: CouponStatus.active.name)
          .where('endDate', isLessThan: now.millisecondsSinceEpoch);

      final querySnapshot = await query.get();

      final batch = _firestore.batch();

      for (final doc in querySnapshot.docs) {
        batch.update(doc.reference, {
          'status': CouponStatus.expired.name,
          'updatedAt': now.millisecondsSinceEpoch,
        });
      }

      await batch.commit();
    } catch (e) {
      debugPrint('Error checking expired coupons: $e');
    }
  }
}
