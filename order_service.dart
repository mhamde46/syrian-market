import 'package:cloud_firestore/cloud_firestore.dart';
import 'order_model.dart';

class OrderService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _ordersCollection = 'orders';

  // Create a new order
  Future<String?> createOrder(OrderModel order) async {
    try {
      final docRef =
          await _firestore.collection(_ordersCollection).add(order.toMap());

      // Update the order with the generated ID
      await docRef.update({'id': docRef.id});

      return docRef.id;
    } catch (e) {
      throw 'حدث خطأ أثناء إنشاء الطلب: $e';
    }
  }

  // Get order by ID
  Future<OrderModel?> getOrder(String orderId) async {
    try {
      final doc =
          await _firestore.collection(_ordersCollection).doc(orderId).get();

      if (doc.exists && doc.data() != null) {
        return OrderModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب الطلب: $e';
    }
  }

  // Get orders for a buyer
  Future<List<OrderModel>> getBuyerOrders({
    required String buyerId,
    OrderStatus? status,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore
          .collection(_ordersCollection)
          .where('buyerId', isEqualTo: buyerId);

      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      query = query.orderBy('createdAt', descending: true);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) =>
              OrderModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب طلبات المشتري: $e';
    }
  }

  // Get orders for a seller
  Future<List<OrderModel>> getSellerOrders({
    required String sellerId,
    OrderStatus? status,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore.collection(_ordersCollection);

      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      query = query.orderBy('createdAt', descending: true);

      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final querySnapshot = await query.get();

      // Filter orders that contain products from this seller
      List<OrderModel> orders = querySnapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>))
          .where((order) => order.sellerIds.contains(sellerId))
          .toList();

      return orders;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب طلبات البائع: $e';
    }
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    try {
      await _firestore.collection(_ordersCollection).doc(orderId).update({
        'status': status.name,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث حالة الطلب: $e';
    }
  }

  // Update order
  Future<void> updateOrder(String orderId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
      await _firestore
          .collection(_ordersCollection)
          .doc(orderId)
          .update(updates);
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث الطلب: $e';
    }
  }

  // Cancel order
  Future<void> cancelOrder(String orderId, String reason) async {
    try {
      await _firestore.collection(_ordersCollection).doc(orderId).update({
        'status': OrderStatus.cancelled.name,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
        'additionalInfo.cancellationReason': reason,
        'additionalInfo.cancelledAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw 'حدث خطأ أثناء إلغاء الطلب: $e';
    }
  }

  // Process payment
  Future<bool> processPayment({
    required String orderId,
    required PaymentMethod method,
    required double amount,
    String? transactionId,
    Map<String, dynamic>? additionalInfo,
  }) async {
    try {
      return await _firestore.runTransaction((transaction) async {
        final orderRef = _firestore.collection(_ordersCollection).doc(orderId);
        final orderDoc = await transaction.get(orderRef);

        if (!orderDoc.exists) {
          throw 'الطلب غير موجود';
        }

        final order = OrderModel.fromMap(orderDoc.data()!);

        if (order.isPaid) {
          throw 'تم دفع هذا الطلب بالفعل';
        }

        // Create payment record
        final payment = PaymentModel(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          method: method,
          status: PaymentStatus.completed,
          amount: amount,
          transactionId: transactionId,
          createdAt: DateTime.now(),
          completedAt: DateTime.now(),
          additionalInfo: additionalInfo,
        );

        // Update order with payment info
        transaction.update(orderRef, {
          'payment': payment.toMap(),
          'status': OrderStatus.confirmed.name,
          'updatedAt': DateTime.now().millisecondsSinceEpoch,
        });

        return true;
      });
    } catch (e) {
      throw 'حدث خطأ أثناء معالجة الدفع: $e';
    }
  }

  // Add tracking number
  Future<void> addTrackingNumber(String orderId, String trackingNumber) async {
    try {
      await _firestore.collection(_ordersCollection).doc(orderId).update({
        'trackingNumber': trackingNumber,
        'status': OrderStatus.shipped.name,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw 'حدث خطأ أثناء إضافة رقم التتبع: $e';
    }
  }

  // Mark order as delivered
  Future<void> markAsDelivered(String orderId) async {
    try {
      await _firestore.collection(_ordersCollection).doc(orderId).update({
        'status': OrderStatus.delivered.name,
        'updatedAt': DateTime.now().millisecondsSinceEpoch,
        'additionalInfo.deliveredAt': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw 'حدث خطأ أثناء تأكيد التسليم: $e';
    }
  }

  // Get order statistics for a user
  Future<Map<String, dynamic>> getOrderStatistics(String userId,
      {bool isSeller = false}) async {
    try {
      Query query;
      if (isSeller) {
        // For sellers, we need to get all orders and filter by seller ID
        query = _firestore.collection(_ordersCollection);
      } else {
        // For buyers
        query = _firestore
            .collection(_ordersCollection)
            .where('buyerId', isEqualTo: userId);
      }

      final querySnapshot = await query.get();

      List<OrderModel> orders = querySnapshot.docs
          .map((doc) =>
              OrderModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();

      if (isSeller) {
        // Filter orders that contain products from this seller
        orders =
            orders.where((order) => order.sellerIds.contains(userId)).toList();
      }

      final totalOrders = orders.length;
      final pendingOrders =
          orders.where((o) => o.status == OrderStatus.pending).length;
      final confirmedOrders =
          orders.where((o) => o.status == OrderStatus.confirmed).length;
      final processingOrders =
          orders.where((o) => o.status == OrderStatus.processing).length;
      final shippedOrders =
          orders.where((o) => o.status == OrderStatus.shipped).length;
      final deliveredOrders =
          orders.where((o) => o.status == OrderStatus.delivered).length;
      final cancelledOrders =
          orders.where((o) => o.status == OrderStatus.cancelled).length;

      final totalRevenue = orders
          .where((o) => o.status == OrderStatus.delivered)
          .fold<double>(0, (acc, order) => acc + order.totalAmount);

      final averageOrderValue =
          deliveredOrders > 0 ? totalRevenue / deliveredOrders : 0.0;

      return {
        'totalOrders': totalOrders,
        'pendingOrders': pendingOrders,
        'confirmedOrders': confirmedOrders,
        'processingOrders': processingOrders,
        'shippedOrders': shippedOrders,
        'deliveredOrders': deliveredOrders,
        'cancelledOrders': cancelledOrders,
        'totalRevenue': totalRevenue,
        'averageOrderValue': averageOrderValue,
        'orders': orders,
      };
    } catch (e) {
      throw 'حدث خطأ أثناء جلب إحصائيات الطلبات: $e';
    }
  }

  // Search orders
  Future<List<OrderModel>> searchOrders({
    required String searchTerm,
    String? userId,
    bool isSeller = false,
    OrderStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore.collection(_ordersCollection);

      if (userId != null && !isSeller) {
        query = query.where('buyerId', isEqualTo: userId);
      }

      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      if (startDate != null) {
        query = query.where('createdAt',
            isGreaterThanOrEqualTo: startDate.millisecondsSinceEpoch);
      }

      if (endDate != null) {
        query = query.where('createdAt',
            isLessThanOrEqualTo: endDate.millisecondsSinceEpoch);
      }

      query = query.orderBy('createdAt', descending: true).limit(limit);

      final querySnapshot = await query.get();

      List<OrderModel> orders = querySnapshot.docs
          .map((doc) => OrderModel.fromMap(doc.data() as Map<String, dynamic>))
          .toList();

      if (isSeller && userId != null) {
        // Filter orders that contain products from this seller
        orders =
            orders.where((order) => order.sellerIds.contains(userId)).toList();
      }

      // Filter by search term (client-side filtering)
      if (searchTerm.isNotEmpty) {
        final searchTermLower = searchTerm.toLowerCase();
        orders = orders.where((order) {
          return order.id.toLowerCase().contains(searchTermLower) ||
              order.buyerName.toLowerCase().contains(searchTermLower) ||
              order.items.any((item) =>
                  item.productName.toLowerCase().contains(searchTermLower)) ||
              (order.trackingNumber?.toLowerCase().contains(searchTermLower) ??
                  false);
        }).toList();
      }

      return orders;
    } catch (e) {
      throw 'حدث خطأ أثناء البحث في الطلبات: $e';
    }
  }

  // Get recent orders
  Future<List<OrderModel>> getRecentOrders({int limit = 10}) async {
    try {
      final query = _firestore
          .collection(_ordersCollection)
          .orderBy('createdAt', descending: true)
          .limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) =>
              OrderModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب الطلبات الحديثة: $e';
    }
  }

  // Get orders stream for real-time updates
  Stream<List<OrderModel>> getBuyerOrdersStream({
    required String buyerId,
    OrderStatus? status,
    int limit = 20,
  }) {
    Query query = _firestore
        .collection(_ordersCollection)
        .where('buyerId', isEqualTo: buyerId);

    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    query = query.orderBy('createdAt', descending: true).limit(limit);

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) =>
              OrderModel.fromMap(Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    });
  }

  // Get order stream for real-time updates
  Stream<OrderModel?> getOrderStream(String orderId) {
    return _firestore
        .collection(_ordersCollection)
        .doc(orderId)
        .snapshots()
        .map((doc) {
      if (doc.exists && doc.data() != null) {
        return OrderModel.fromMap(doc.data()!);
      }
      return null;
    });
  }

  // Calculate order totals
  Map<String, double> calculateOrderTotals({
    required List<OrderItemModel> items,
    double shippingCost = 0.0,
    double taxRate = 0.0,
    double discountAmount = 0.0,
  }) {
    final subtotal =
        items.fold<double>(0, (acc, item) => acc + item.totalPrice);
    final tax = subtotal * taxRate;
    final total = subtotal + shippingCost + tax - discountAmount;

    return {
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'tax': tax,
      'discountAmount': discountAmount,
      'total': total,
    };
  }

  // Validate order before creation
  bool validateOrder(OrderModel order) {
    if (order.items.isEmpty) return false;
    if (order.buyerId.isEmpty) return false;
    if (order.totalAmount <= 0) return false;
    return true;
  }

  // Delete order (admin only)
  Future<void> deleteOrder(String orderId) async {
    try {
      await _firestore.collection(_ordersCollection).doc(orderId).delete();
    } catch (e) {
      throw 'حدث خطأ أثناء حذف الطلب: $e';
    }
  }
}
