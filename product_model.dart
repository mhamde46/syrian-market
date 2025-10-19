enum ProductStatus {
  available,
  sold,
  pending,
  inactive,
}

enum ProductCondition {
  newItem,
  excellent,
  good,
  acceptable,
}

class ProductModel {
  final String id;
  final String name;
  final String description;
  final double price;
  final String category;
  final ProductCondition condition;
  final List<String> imageUrls;
  final String sellerId;
  final String sellerName;
  final String sellerCity;
  final ProductStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int viewCount;
  final int favoriteCount;
  final bool isNegotiable;
  final Map<String, dynamic>? additionalInfo;

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    required this.condition,
    required this.imageUrls,
    required this.sellerId,
    required this.sellerName,
    required this.sellerCity,
    this.status = ProductStatus.available,
    required this.createdAt,
    this.updatedAt,
    this.viewCount = 0,
    this.favoriteCount = 0,
    this.isNegotiable = false,
    this.additionalInfo,
  });

  // Convert ProductModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'condition': condition.name,
      'imageUrls': imageUrls,
      'sellerId': sellerId,
      'sellerName': sellerName,
      'sellerCity': sellerCity,
      'status': status.name,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
      'viewCount': viewCount,
      'favoriteCount': favoriteCount,
      'isNegotiable': isNegotiable,
      'additionalInfo': additionalInfo,
    };
  }

  // Create ProductModel from Firestore Map
  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      price: (map['price'] ?? 0.0).toDouble(),
      category: map['category'] ?? '',
      condition: (() {
        final cond = map['condition'];
        if (cond == null) return ProductCondition.good;
        // Accept both legacy 'new_item' and new 'newItem'
        if (cond == 'new_item' || cond == 'newItem') {
          return ProductCondition.newItem;
        }
        return ProductCondition.values.firstWhere(
          (e) => e.name == cond,
          orElse: () => ProductCondition.good,
        );
      })(),
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      sellerId: map['sellerId'] ?? '',
      sellerName: map['sellerName'] ?? '',
      sellerCity: map['sellerCity'] ?? '',
      status: ProductStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => ProductStatus.available,
      ),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] ?? 0),
      updatedAt: map['updatedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['updatedAt'])
          : null,
      viewCount: map['viewCount'] ?? 0,
      favoriteCount: map['favoriteCount'] ?? 0,
      isNegotiable: map['isNegotiable'] ?? false,
      additionalInfo: map['additionalInfo'],
    );
  }

  // Create a copy of ProductModel with updated fields
  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? category,
    ProductCondition? condition,
    List<String>? imageUrls,
    String? sellerId,
    String? sellerName,
    String? sellerCity,
    ProductStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? viewCount,
    int? favoriteCount,
    bool? isNegotiable,
    Map<String, dynamic>? additionalInfo,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      condition: condition ?? this.condition,
      imageUrls: imageUrls ?? this.imageUrls,
      sellerId: sellerId ?? this.sellerId,
      sellerName: sellerName ?? this.sellerName,
      sellerCity: sellerCity ?? this.sellerCity,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      viewCount: viewCount ?? this.viewCount,
      favoriteCount: favoriteCount ?? this.favoriteCount,
      isNegotiable: isNegotiable ?? this.isNegotiable,
      additionalInfo: additionalInfo ?? this.additionalInfo,
    );
  }

  // Helper methods
  String get conditionDisplayName {
    switch (condition) {
      case ProductCondition.newItem:
        return 'جديد';
      case ProductCondition.excellent:
        return 'مستعمل - ممتاز';
      case ProductCondition.good:
        return 'مستعمل - جيد';
      case ProductCondition.acceptable:
        return 'مستعمل - مقبول';
    }
  }

  String get statusDisplayName {
    switch (status) {
      case ProductStatus.available:
        return 'متاح';
      case ProductStatus.sold:
        return 'مباع';
      case ProductStatus.pending:
        return 'قيد المراجعة';
      case ProductStatus.inactive:
        return 'غير نشط';
    }
  }

  String get formattedPrice {
    return '${price.toStringAsFixed(0)} ل.س';
  }

  String get mainImageUrl {
    return imageUrls.isNotEmpty ? imageUrls.first : '';
  }

  bool get hasImages {
    return imageUrls.isNotEmpty;
  }

  @override
  String toString() {
    return 'ProductModel(id: $id, name: $name, price: $price, category: $category, condition: $condition, sellerId: $sellerId, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductModel &&
        other.id == id &&
        other.name == name &&
        other.description == description &&
        other.price == price &&
        other.category == category &&
        other.condition == condition &&
        other.sellerId == sellerId &&
        other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        name.hashCode ^
        description.hashCode ^
        price.hashCode ^
        category.hashCode ^
        condition.hashCode ^
        sellerId.hashCode ^
        status.hashCode;
  }
}
