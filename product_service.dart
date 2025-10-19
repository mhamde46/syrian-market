import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'product_model.dart';

class ProductService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'products';

  // Add a new product
  Future<String?> addProduct(ProductModel product) async {
    try {
      final docRef =
          await _firestore.collection(_collection).add(product.toMap());

      // Update the product with the generated ID
      await docRef.update({'id': docRef.id});

      return docRef.id;
    } catch (e) {
      throw 'حدث خطأ أثناء إضافة المنتج: $e';
    }
  }

  // Get product by ID
  Future<ProductModel?> getProduct(String productId) async {
    try {
      final doc = await _firestore.collection(_collection).doc(productId).get();

      if (doc.exists && doc.data() != null) {
        return ProductModel.fromMap(doc.data()!);
      }
      return null;
    } catch (e) {
      throw 'حدث خطأ أثناء جلب المنتج: $e';
    }
  }

  // Get all products with optional filters
  Future<List<ProductModel>> getProducts({
    String? category,
    ProductStatus? status,
    String? sellerId,
    int limit = 20,
    DocumentSnapshot? lastDocument,
  }) async {
    try {
      Query query = _firestore.collection(_collection);

      // Apply filters
      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      if (status != null) {
        query = query.where('status', isEqualTo: status.name);
      }

      if (sellerId != null && sellerId.isNotEmpty) {
        query = query.where('sellerId', isEqualTo: sellerId);
      }

      // Order by creation date (newest first)
      query = query.orderBy('createdAt', descending: true);

      // Apply pagination
      if (lastDocument != null) {
        query = query.startAfterDocument(lastDocument);
      }

      query = query.limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب المنتجات: $e';
    }
  }

  // Search products
  Future<List<ProductModel>> searchProducts({
    required String searchTerm,
    String? category,
    double? minPrice,
    double? maxPrice,
    ProductCondition? condition,
    String? city,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore.collection(_collection);

      // Filter by status (only available products)
      query = query.where('status', isEqualTo: ProductStatus.available.name);

      // Apply filters
      if (category != null && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }

      if (condition != null) {
        query = query.where('condition', isEqualTo: condition.name);
      }

      if (city != null && city.isNotEmpty) {
        query = query.where('sellerCity', isEqualTo: city);
      }

      if (minPrice != null) {
        query = query.where('price', isGreaterThanOrEqualTo: minPrice);
      }

      if (maxPrice != null) {
        query = query.where('price', isLessThanOrEqualTo: maxPrice);
      }

      query = query.orderBy('createdAt', descending: true);
      query = query.limit(limit);

      final querySnapshot = await query.get();

      List<ProductModel> products = querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();

      // Filter by search term (client-side filtering for name and description)
      if (searchTerm.isNotEmpty) {
        final searchTermLower = searchTerm.toLowerCase();
        products = products.where((product) {
          return product.name.toLowerCase().contains(searchTermLower) ||
              product.description.toLowerCase().contains(searchTermLower);
        }).toList();
      }

      return products;
    } catch (e) {
      throw 'حدث خطأ أثناء البحث: $e';
    }
  }

  // Get products by category
  Future<List<ProductModel>> getProductsByCategory(String category,
      {int limit = 20}) async {
    return getProducts(
        category: category, status: ProductStatus.available, limit: limit);
  }

  // Get seller's products
  Future<List<ProductModel>> getSellerProducts(String sellerId,
      {int limit = 20}) async {
    return getProducts(sellerId: sellerId, limit: limit);
  }

  // Get recently sold products
  Future<List<ProductModel>> getRecentlySoldProducts({int limit = 20}) async {
    try {
      final query = _firestore
          .collection(_collection)
          .where('status', isEqualTo: ProductStatus.sold.name)
          .orderBy('updatedAt', descending: true)
          .limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب المنتجات المباعة: $e';
    }
  }

  // Update product
  Future<void> updateProduct(
      String productId, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = DateTime.now().millisecondsSinceEpoch;
      await _firestore.collection(_collection).doc(productId).update(updates);
    } catch (e) {
      throw 'حدث خطأ أثناء تحديث المنتج: $e';
    }
  }

  // Mark product as sold
  Future<void> markProductAsSold(String productId) async {
    await updateProduct(productId, {
      'status': ProductStatus.sold.name,
    });
  }

  // Increment view count
  Future<void> incrementViewCount(String productId) async {
    try {
      await _firestore.collection(_collection).doc(productId).update({
        'viewCount': FieldValue.increment(1),
      });
    } catch (e) {
      // Silently fail for view count increment
      debugPrint('Error incrementing view count: $e');
    }
  }

  // Increment favorite count
  Future<void> incrementFavoriteCount(String productId) async {
    try {
      await _firestore.collection(_collection).doc(productId).update({
        'favoriteCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw 'حدث خطأ أثناء إضافة المنتج للمفضلة: $e';
    }
  }

  // Decrement favorite count
  Future<void> decrementFavoriteCount(String productId) async {
    try {
      await _firestore.collection(_collection).doc(productId).update({
        'favoriteCount': FieldValue.increment(-1),
      });
    } catch (e) {
      throw 'حدث خطأ أثناء إزالة المنتج من المفضلة: $e';
    }
  }

  // Delete product
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection(_collection).doc(productId).delete();
    } catch (e) {
      throw 'حدث خطأ أثناء حذف المنتج: $e';
    }
  }

  // Get product categories
  Future<List<String>> getCategories() async {
    try {
      final query = _firestore
          .collection(_collection)
          .where('status', isEqualTo: ProductStatus.available.name);

      final querySnapshot = await query.get();

      final categories = <String>{};
      for (final doc in querySnapshot.docs) {
        final data = Map<String, dynamic>.from(doc.data() as Map);
        if (data['category'] != null) {
          categories.add(data['category']);
        }
      }

      return categories.toList()..sort();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب الفئات: $e';
    }
  }

  // Get popular products (by view count)
  Future<List<ProductModel>> getPopularProducts({int limit = 10}) async {
    try {
      final query = _firestore
          .collection(_collection)
          .where('status', isEqualTo: ProductStatus.available.name)
          .orderBy('viewCount', descending: true)
          .limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب المنتجات الشائعة: $e';
    }
  }

  // Get featured products (by favorite count)
  Future<List<ProductModel>> getFeaturedProducts({int limit = 10}) async {
    try {
      final query = _firestore
          .collection(_collection)
          .where('status', isEqualTo: ProductStatus.available.name)
          .orderBy('favoriteCount', descending: true)
          .limit(limit);

      final querySnapshot = await query.get();

      return querySnapshot.docs
          .map((doc) => ProductModel.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    } catch (e) {
      throw 'حدث خطأ أثناء جلب المنتجات المميزة: $e';
    }
  }

  // Get products stream for real-time updates
  Stream<List<ProductModel>> getProductsStream({
    String? category,
    ProductStatus? status,
    String? sellerId,
    int limit = 20,
  }) {
    Query query = _firestore.collection(_collection);

    if (category != null && category.isNotEmpty) {
      query = query.where('category', isEqualTo: category);
    }

    if (status != null) {
      query = query.where('status', isEqualTo: status.name);
    }

    if (sellerId != null && sellerId.isNotEmpty) {
      query = query.where('sellerId', isEqualTo: sellerId);
    }

    query = query.orderBy('createdAt', descending: true).limit(limit);

    return query.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(
              Map<String, dynamic>.from(doc.data() as Map)))
          .toList();
    });
  }
}
