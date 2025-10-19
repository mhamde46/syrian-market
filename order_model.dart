enum OrderStatus {
  pending,
  confirmed,
  processing,
  shipped,
  delivered,
  cancelled,
  refunded,
}

enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded,
  cancelled,
}

enum PaymentMethod {
  cash,
  creditCard,
  debitCard,
  bankTransfer,
  digitalWallet,
  cryptocurrency,
}

enum DeliveryMethod {
  pickup,
  delivery,
  shipping,
}

class OrderItemModel {
  final String productId;
  final String productName;
  final String productImage;
  final double price;
  final int quantity;
  final String sellerId;
  final String sellerName;
  final Map<String, dynamic>? productDetails;

  OrderItemModel({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.price,
    required this.quantity,
    required this.sellerId,
    required this.sellerName,
    this.productDetails,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'productImage': productImage,
      'price': price,
      'quantity': quantity,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'productDetails': productDetails,
    };
  }

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      productImage: map['productImage'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      quantity: map['quantity'] ?? 1,
      sellerId: map['sellerId'] ?? '',
      sellerName: map['sellerName'] ?? '',
      productDetails: map['productDetails'],
    );
  }

  double get totalPrice => price * quantity;

  String get formattedPrice => '${price.toStringAsFixed(0)} ل.س';
  String get formattedTotalPrice => '${totalPrice.toStringAsFixed(0)} ل.س';
}

class PaymentModel {
  final String id;
  final PaymentMethod method;
  final PaymentStatus status;
  final double amount;
  final String currency;
  final String? transactionId;
  final String? gatewayResponse;
  final DateTime createdAt;
  final DateTime? completedAt;
  final Map<String, dynamic>? additionalInfo;

  PaymentModel({
    required this.id,
    required this.method,
    required this.status,
    required this.amount,
    this.currency = 'SYP',
    this.transactionId,
    this.gatewayResponse,
    required this.createdAt,
    this.completedAt,
    this.additionalInfo,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'method': method.name,
      'status': status.name,
      'amount': amount,
      'currency': currency,
      'transactionId': transactionId,
      'gatewayResponse': gatewayResponse,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'completedAt': completedAt?.millisecondsSinceEpoch,
      'additionalInfo': additionalInfo,
    };
  }

  factory PaymentModel.fromMap(Map<String, dynamic> map) {
    return PaymentModel(
      id: map['id'] ?? '',
      method: PaymentMethod.values.firstWhere(
        (e) => e.name == map['method'],
        orElse: () => PaymentMethod.cash,
      ),
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => PaymentStatus.pending,
      ),
      amount: (map['amount'] ?? 0.0).toDouble(),
      currency: map['currency'] ?? 'SYP',
      transactionId: map['transactionId'],
      gatewayResponse: map['gatewayResponse'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      completedAt: map['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completedAt'])
          : null,
      additionalInfo: map['additionalInfo'],
    );
  }

  String get methodDisplayName {
    switch (method) {
      case PaymentMethod.cash:
        return 'دفع نقدي';
      case PaymentMethod.creditCard:
        return 'بطاقة ائتمان';
      case PaymentMethod.debitCard:
        return 'بطاقة خصم';
      case PaymentMethod.bankTransfer:
        return 'تحويل بنكي';
      case PaymentMethod.digitalWallet:
        return 'محفظة رقمية';
      case PaymentMethod.cryptocurrency:
        return 'عملة رقمية';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case PaymentStatus.pending:
        return 'قيد الانتظار';
      case PaymentStatus.completed:
        return 'مكتمل';
      case PaymentStatus.failed:
        return 'فشل';
      case PaymentStatus.refunded:
        return 'مسترد';
      case PaymentStatus.cancelled:
        return 'ملغي';
    }
  }

  String get formattedAmount => '${amount.toStringAsFixed(0)} $currency';
}

class OrderModel {
  final String id;
  final String buyerId;
  final String buyerName;
  final String buyerPhone;
  final String buyerEmail;
  final List<OrderItemModel> items;
  final double subtotal;
  final double shippingCost;
  final double tax;
  final double discountAmount;
  final String? couponCode;
  final double totalAmount;
  final OrderStatus status;
  final PaymentModel? payment;
  final DeliveryMethod deliveryMethod;
  final Map<String, dynamic>? shippingAddress;
  final Map<String, dynamic>? billingAddress;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? estimatedDelivery;
  final String? trackingNumber;
  final Map<String, dynamic>? additionalInfo;

  OrderModel({
    required this.id,
    required this.buyerId,
    required this.buyerName,
    required this.buyerPhone,
    required this.buyerEmail,
    required this.items,
    required this.subtotal,
    this.shippingCost = 0.0,
    this.tax = 0.0,
    this.discountAmount = 0.0,
    this.couponCode,
    required this.totalAmount,
    this.status = OrderStatus.pending,
    this.payment,
    this.deliveryMethod = DeliveryMethod.delivery,
    this.shippingAddress,
    this.billingAddress,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.estimatedDelivery,
    this.trackingNumber,
    this.additionalInfo,
  });

  // Convert OrderModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'buyerId': buyerId,
      'buyerName': buyerName,
      'buyerPhone': buyerPhone,
      'buyerEmail': buyerEmail,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'shippingCost': shippingCost,
      'tax': tax,
      'discountAmount': discountAmount,
      'couponCode': couponCode,
      'totalAmount': totalAmount,
      'status': status.name,
      'payment': payment?.toMap(),
      'deliveryMethod': deliveryMethod.name,
      'shippingAddress': shippingAddress,
      'billingAddress': billingAddress,
      'notes': notes,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
      'estimatedDelivery': estimatedDelivery?.millisecondsSinceEpoch,
      'trackingNumber': trackingNumber,
      'additionalInfo': additionalInfo,
    };
  }

  // Create OrderModel from Firestore Map
  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] ?? '',
      buyerId: map['buyerId'] ?? '',
      buyerName: map['buyerName'] ?? '',
      buyerPhone: map['buyerPhone'] ?? '',
      buyerEmail: map['buyerEmail'] ?? '',
      items: (map['items'] as List<dynamic>?)
              ?.map((itemMap) => OrderItemModel.fromMap(itemMap))
              .toList() ??
          [],
      subtotal: (map['subtotal'] ?? 0.0).toDouble(),
      shippingCost: (map['shippingCost'] ?? 0.0).toDouble(),
      tax: (map['tax'] ?? 0.0).toDouble(),
      discountAmount: (map['discountAmount'] ?? 0.0).toDouble(),
      couponCode: map['couponCode'],
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      status: OrderStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => OrderStatus.pending,
      ),
      payment:
          map['payment'] != null ? PaymentModel.fromMap(map['payment']) : null,
      deliveryMethod: DeliveryMethod.values.firstWhere(
        (e) => e.name == map['deliveryMethod'],
        orElse: () => DeliveryMethod.delivery,
      ),
      shippingAddress: map['shippingAddress'],
      billingAddress: map['billingAddress'],
      notes: map['notes'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
      estimatedDelivery: map['estimatedDelivery'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['estimatedDelivery'])
          : null,
      trackingNumber: map['trackingNumber'],
      additionalInfo: map['additionalInfo'],
    );
  }

  // Create a copy of OrderModel with updated fields
  OrderModel copyWith({
    String? id,
    String? buyerId,
    String? buyerName,
    String? buyerPhone,
    String? buyerEmail,
    List<OrderItemModel>? items,
    double? subtotal,
    double? shippingCost,
    double? tax,
    double? discountAmount,
    String? couponCode,
    double? totalAmount,
    OrderStatus? status,
    PaymentModel? payment,
    DeliveryMethod? deliveryMethod,
    Map<String, dynamic>? shippingAddress,
    Map<String, dynamic>? billingAddress,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? estimatedDelivery,
    String? trackingNumber,
    Map<String, dynamic>? additionalInfo,
  }) {
    return OrderModel(
      id: id ?? this.id,
      buyerId: buyerId ?? this.buyerId,
      buyerName: buyerName ?? this.buyerName,
      buyerPhone: buyerPhone ?? this.buyerPhone,
      buyerEmail: buyerEmail ?? this.buyerEmail,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      shippingCost: shippingCost ?? this.shippingCost,
      tax: tax ?? this.tax,
      discountAmount: discountAmount ?? this.discountAmount,
      couponCode: couponCode ?? this.couponCode,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      payment: payment ?? this.payment,
      deliveryMethod: deliveryMethod ?? this.deliveryMethod,
      shippingAddress: shippingAddress ?? this.shippingAddress,
      billingAddress: billingAddress ?? this.billingAddress,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      estimatedDelivery: estimatedDelivery ?? this.estimatedDelivery,
      trackingNumber: trackingNumber ?? this.trackingNumber,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  // Helper methods
  String get statusDisplayName {
    switch (status) {
      case OrderStatus.pending:
        return 'قيد الانتظار';
      case OrderStatus.confirmed:
        return 'مؤكد';
      case OrderStatus.processing:
        return 'قيد المعالجة';
      case OrderStatus.shipped:
        return 'تم الشحن';
      case OrderStatus.delivered:
        return 'تم التسليم';
      case OrderStatus.cancelled:
        return 'ملغي';
      case OrderStatus.refunded:
        return 'مسترد';
    }
  }

  String get deliveryMethodDisplayName {
    switch (deliveryMethod) {
      case DeliveryMethod.pickup:
        return 'استلام شخصي';
      case DeliveryMethod.delivery:
        return 'توصيل';
      case DeliveryMethod.shipping:
        return 'شحن';
    }
  }

  String get formattedSubtotal => '${subtotal.toStringAsFixed(0)} ل.س';
  String get formattedShippingCost => '${shippingCost.toStringAsFixed(0)} ل.س';
  String get formattedTax => '${tax.toStringAsFixed(0)} ل.س';
  String get formattedDiscountAmount =>
      '${discountAmount.toStringAsFixed(0)} ل.س';
  String get formattedTotalAmount => '${totalAmount.toStringAsFixed(0)} ل.س';

  int get itemCount => items.fold(0, (acc, item) => acc + item.quantity);

  List<String> get sellerIds =>
      items.map((item) => item.sellerId).toSet().toList();

  bool get isPaid => payment?.status == PaymentStatus.completed;

  bool get canBeCancelled {
    return status == OrderStatus.pending || status == OrderStatus.confirmed;
  }

  bool get canBeRefunded {
    return status == OrderStatus.delivered && isPaid;
  }

  String get orderNumber => 'ORD-${id.substring(0, 8).toUpperCase()}';

  String get formattedCreatedDate {
    return '${createdAt.day}/${createdAt.month}/${createdAt.year}';
  }

  String get estimatedDeliveryText {
    if (estimatedDelivery == null) return 'غير محدد';
    return '${estimatedDelivery!.day}/${estimatedDelivery!.month}/${estimatedDelivery!.year}';
  }

  @override
  String toString() {
    return 'OrderModel(id: $id, buyerId: $buyerId, totalAmount: $totalAmount, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is OrderModel &&
        other.id == id &&
        other.buyerId == buyerId &&
        other.totalAmount == totalAmount &&
        other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        buyerId.hashCode ^
        totalAmount.hashCode ^
        status.hashCode;
  }
}
