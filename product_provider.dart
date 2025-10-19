import 'package:flutter/foundation.dart';
import 'product_model.dart';
import 'product_service.dart';

class ProductProvider with ChangeNotifier {
  final ProductService _productService = ProductService();

  List<ProductModel> _products = [];
  List<ProductModel> _featuredProducts = [];
  List<ProductModel> _popularProducts = [];
  List<ProductModel> _recentlySoldProducts = [];
  List<String> _categories = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  // Getters
  List<ProductModel> get products => _products;
  List<ProductModel> get featuredProducts => _featuredProducts;
  List<ProductModel> get popularProducts => _popularProducts;
  List<ProductModel> get recentlySoldProducts => _recentlySoldProducts;
  List<String> get categories => _categories;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get errorMessage => _errorMessage;

  // Load all products
  Future<void> loadProducts({
    String? category,
    ProductStatus? status,
    bool refresh = false,
  }) async {
    try {
      if (refresh || _products.isEmpty) {
        _setLoading(true);
      } else {
        _setLoadingMore(true);
      }

      _clearError();

      final products = await _productService.getProducts(
        category: category,
        status: status ?? ProductStatus.available,
      );

      if (refresh || _products.isEmpty) {
        _products = products;
      } else {
        _products.addAll(products);
      }

      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
      _setLoadingMore(false);
    }
  }

  // Load featured products
  Future<void> loadFeaturedProducts() async {
    try {
      _featuredProducts = await _productService.getFeaturedProducts();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading featured products: $e');
    }
  }

  // Load popular products
  Future<void> loadPopularProducts() async {
    try {
      _popularProducts = await _productService.getPopularProducts();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading popular products: $e');
    }
  }

  // Load recently sold products
  Future<void> loadRecentlySoldProducts() async {
    try {
      _recentlySoldProducts = await _productService.getRecentlySoldProducts();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading recently sold products: $e');
    }
  }

  // Load categories
  Future<void> loadCategories() async {
    try {
      _categories = await _productService.getCategories();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading categories: $e');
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
  }) async {
    try {
      _clearError();
      return await _productService.searchProducts(
        searchTerm: searchTerm,
        category: category,
        minPrice: minPrice,
        maxPrice: maxPrice,
        condition: condition,
        city: city,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Get product by ID
  Future<ProductModel?> getProduct(String productId) async {
    try {
      _clearError();

      // First check if product is already in memory
      final existingProduct = _products.firstWhere(
        (product) => product.id == productId,
        orElse: () => ProductModel(
          id: '',
          name: '',
          description: '',
          price: 0,
          category: '',
          condition: ProductCondition.good,
          imageUrls: [],
          sellerId: '',
          sellerName: '',
          sellerCity: '',
          createdAt: DateTime.now(),
        ),
      );

      if (existingProduct.id.isNotEmpty) {
        // Increment view count
        _productService.incrementViewCount(productId);
        return existingProduct;
      }

      // If not in memory, fetch from service
      final product = await _productService.getProduct(productId);
      if (product != null) {
        // Increment view count
        _productService.incrementViewCount(productId);
      }
      return product;
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Add product
  Future<bool> addProduct({
    required String name,
    required String description,
    required double price,
    required String category,
    required ProductCondition condition,
    required List<String> imageUrls,
    required String sellerId,
    required String sellerName,
    required String sellerCity,
    bool isNegotiable = false,
    Map<String, dynamic>? additionalInfo,
  }) async {
    try {
      _clearError();

      final product = ProductModel(
        id: '', // Will be set by the service
        name: name,
        description: description,
        price: price,
        category: category,
        condition: condition,
        imageUrls: imageUrls,
        sellerId: sellerId,
        sellerName: sellerName,
        sellerCity: sellerCity,
        isNegotiable: isNegotiable,
        additionalInfo: additionalInfo,
        createdAt: DateTime.now(),
      );

      final productId = await _productService.addProduct(product);

      if (productId != null) {
        // Add to local list
        final newProduct = product.copyWith(id: productId);
        _products.insert(0, newProduct);
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Update product
  Future<bool> updateProduct(
      String productId, Map<String, dynamic> updates) async {
    try {
      _clearError();
      await _productService.updateProduct(productId, updates);

      // Update local list
      final index = _products.indexWhere((product) => product.id == productId);
      if (index != -1) {
        // Refresh the product from service to get updated data
        final updatedProduct = await _productService.getProduct(productId);
        if (updatedProduct != null) {
          _products[index] = updatedProduct;
          notifyListeners();
        }
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Mark product as sold
  Future<bool> markProductAsSold(String productId) async {
    try {
      _clearError();
      await _productService.markProductAsSold(productId);

      // Update local list
      final index = _products.indexWhere((product) => product.id == productId);
      if (index != -1) {
        _products[index] = _products[index].copyWith(
          status: ProductStatus.sold,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Delete product
  Future<bool> deleteProduct(String productId) async {
    try {
      _clearError();
      await _productService.deleteProduct(productId);

      // Remove from local list
      _products.removeWhere((product) => product.id == productId);
      notifyListeners();

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Toggle favorite
  Future<bool> toggleFavorite(String productId, bool isFavorite) async {
    try {
      _clearError();

      if (isFavorite) {
        await _productService.incrementFavoriteCount(productId);
      } else {
        await _productService.decrementFavoriteCount(productId);
      }

      // Update local list
      final index = _products.indexWhere((product) => product.id == productId);
      if (index != -1) {
        final currentCount = _products[index].favoriteCount;
        _products[index] = _products[index].copyWith(
          favoriteCount: isFavorite ? currentCount + 1 : currentCount - 1,
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Get products by category
  Future<List<ProductModel>> getProductsByCategory(String category) async {
    try {
      _clearError();
      return await _productService.getProductsByCategory(category);
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Get seller's products
  Future<List<ProductModel>> getSellerProducts(String sellerId) async {
    try {
      _clearError();
      return await _productService.getSellerProducts(sellerId);
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Refresh all data
  Future<void> refreshAll() async {
    await Future.wait([
      loadProducts(refresh: true),
      loadFeaturedProducts(),
      loadPopularProducts(),
      loadRecentlySoldProducts(),
      loadCategories(),
    ]);
  }

  // Clear products
  void clearProducts() {
    _products.clear();
    notifyListeners();
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    if (loading) _clearError();
    notifyListeners();
  }

  void _setLoadingMore(bool loading) {
    _isLoadingMore = loading;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _isLoading = false;
    _isLoadingMore = false;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }
}
