import 'package:flutter/foundation.dart';
import 'coupon_model.dart';
import 'coupon_service.dart';

class CouponProvider with ChangeNotifier {
  final CouponService _couponService = CouponService();

  List<CouponModel> _activeCoupons = [];
  List<CouponModel> _myCoupons = [];
  List<CouponUsageModel> _couponUsage = [];
  CouponModel? _appliedCoupon;

  bool _isLoading = false;
  bool _isValidating = false;
  bool _isCreating = false;
  String? _errorMessage;

  // Getters
  List<CouponModel> get activeCoupons => _activeCoupons;
  List<CouponModel> get myCoupons => _myCoupons;
  List<CouponUsageModel> get couponUsage => _couponUsage;
  CouponModel? get appliedCoupon => _appliedCoupon;
  bool get isLoading => _isLoading;
  bool get isValidating => _isValidating;
  bool get isCreating => _isCreating;
  String? get errorMessage => _errorMessage;

  // Load active coupons
  Future<void> loadActiveCoupons({bool refresh = false}) async {
    try {
      if (refresh || _activeCoupons.isEmpty) {
        _setLoading(true);
      }

      _clearError();

      final coupons = await _couponService.getActiveCoupons();
      _activeCoupons = coupons;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Load user's created coupons
  Future<void> loadMyCoupons({
    required String userId,
    bool refresh = false,
  }) async {
    try {
      if (refresh || _myCoupons.isEmpty) {
        _setLoading(true);
      }

      _clearError();

      final coupons = await _couponService.getUserCoupons(userId);
      _myCoupons = coupons;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Load coupon usage history
  Future<void> loadCouponUsage({
    String? couponId,
    String? userId,
    bool refresh = false,
  }) async {
    try {
      if (refresh || _couponUsage.isEmpty) {
        _setLoading(true);
      }

      _clearError();

      final usage = await _couponService.getCouponUsage(
        couponId: couponId,
        userId: userId,
      );
      _couponUsage = usage;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Create coupon
  Future<bool> createCoupon({
    required String code,
    required String title,
    required String description,
    required CouponType type,
    required double value,
    double? minimumAmount,
    double? maximumDiscount,
    required DateTime startDate,
    required DateTime endDate,
    int? usageLimit,
    List<String> applicableCategories = const [],
    List<String> applicableProducts = const [],
    List<String> excludedProducts = const [],
    String? createdBy,
    Map<String, dynamic>? additionalInfo,
  }) async {
    try {
      _setCreating(true);
      _clearError();

      final coupon = CouponModel(
        id: '', // Will be set by the service
        code: code.toUpperCase(),
        title: title,
        description: description,
        type: type,
        value: value,
        minimumAmount: minimumAmount,
        maximumDiscount: maximumDiscount,
        startDate: startDate,
        endDate: endDate,
        usageLimit: usageLimit,
        applicableCategories: applicableCategories,
        applicableProducts: applicableProducts,
        excludedProducts: excludedProducts,
        createdBy: createdBy,
        additionalInfo: additionalInfo,
        createdAt: DateTime.now(),
      );

      final couponId = await _couponService.createCoupon(coupon);

      if (couponId != null) {
        // Add to local list
        final newCoupon = coupon.copyWith(id: couponId);
        _myCoupons.insert(0, newCoupon);

        // Add to active coupons if it's active
        if (newCoupon.isActive) {
          _activeCoupons.insert(0, newCoupon);
        }

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setCreating(false);
    }
  }

  // Validate and apply coupon
  Future<Map<String, dynamic>?> validateAndApplyCoupon({
    required String couponCode,
    required String userId,
    required double amount,
    required List<Map<String, dynamic>> items,
  }) async {
    try {
      _setValidating(true);
      _clearError();

      final result = await _couponService.validateAndApplyCoupon(
        couponCode: couponCode,
        userId: userId,
        amount: amount,
        items: items,
      );

      if (result['valid'] == true) {
        _appliedCoupon = result['coupon'];
        notifyListeners();
        return result;
      } else {
        _setError(result['error']);
        return null;
      }
    } catch (e) {
      _setError(e.toString());
      return null;
    } finally {
      _setValidating(false);
    }
  }

  // Use coupon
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
      _clearError();

      final success = await _couponService.useCoupon(
        couponId: couponId,
        userId: userId,
        userName: userName,
        orderId: orderId,
        originalAmount: originalAmount,
        discountAmount: discountAmount,
        finalAmount: finalAmount,
      );

      if (success) {
        // Update local coupon data
        await _updateLocalCoupon(couponId);

        // Clear applied coupon
        _appliedCoupon = null;
        notifyListeners();

        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Get coupon by code
  Future<CouponModel?> getCouponByCode(String code) async {
    try {
      _clearError();
      return await _couponService.getCouponByCode(code);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Get coupon by ID
  Future<CouponModel?> getCoupon(String couponId) async {
    try {
      _clearError();
      return await _couponService.getCoupon(couponId);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Update coupon
  Future<bool> updateCoupon(
      String couponId, Map<String, dynamic> updates) async {
    try {
      _clearError();
      await _couponService.updateCoupon(couponId, updates);

      // Update local lists
      await _updateLocalCoupon(couponId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Disable coupon
  Future<bool> disableCoupon(String couponId) async {
    try {
      _clearError();
      await _couponService.disableCoupon(couponId);

      // Update local lists
      await _updateLocalCoupon(couponId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Enable coupon
  Future<bool> enableCoupon(String couponId) async {
    try {
      _clearError();
      await _couponService.enableCoupon(couponId);

      // Update local lists
      await _updateLocalCoupon(couponId);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Delete coupon
  Future<bool> deleteCoupon(String couponId) async {
    try {
      _clearError();
      await _couponService.deleteCoupon(couponId);

      // Remove from local lists
      _activeCoupons.removeWhere((c) => c.id == couponId);
      _myCoupons.removeWhere((c) => c.id == couponId);

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Search coupons
  Future<List<CouponModel>> searchCoupons({
    required String searchTerm,
    CouponType? type,
    CouponStatus? status,
    bool activeOnly = false,
  }) async {
    try {
      _clearError();
      return await _couponService.searchCoupons(
        searchTerm: searchTerm,
        type: type,
        status: status,
        activeOnly: activeOnly,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Get coupon statistics
  Future<Map<String, dynamic>?> getCouponStatistics(String couponId) async {
    try {
      _clearError();
      return await _couponService.getCouponStatistics(couponId);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Clear applied coupon
  void clearAppliedCoupon() {
    _appliedCoupon = null;
    notifyListeners();
  }

  // Calculate discount for applied coupon
  double calculateDiscount(double amount) {
    if (_appliedCoupon == null) return 0.0;
    return _appliedCoupon!.calculateDiscount(amount);
  }

  // Check if coupon is applicable to product
  bool isCouponApplicableToProduct(String productId, String category) {
    if (_appliedCoupon == null) return false;
    return _appliedCoupon!.isApplicableToProduct(productId, category);
  }

  // Get user's coupon usage
  Future<List<CouponUsageModel>> getUserCouponUsage(String userId) async {
    try {
      _clearError();
      return await _couponService.getUserCouponUsage(userId);
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Refresh all data
  Future<void> refreshAll({String? userId}) async {
    final futures = <Future>[
      loadActiveCoupons(refresh: true),
    ];

    if (userId != null) {
      futures.addAll([
        loadMyCoupons(userId: userId, refresh: true),
        loadCouponUsage(userId: userId, refresh: true),
      ]);
    }

    await Future.wait(futures);
  }

  // Update local coupon data
  Future<void> _updateLocalCoupon(String couponId) async {
    try {
      final updatedCoupon = await _couponService.getCoupon(couponId);
      if (updatedCoupon == null) return;

      // Update in active coupons
      final activeIndex = _activeCoupons.indexWhere((c) => c.id == couponId);
      if (activeIndex != -1) {
        if (updatedCoupon.isActive) {
          _activeCoupons[activeIndex] = updatedCoupon;
        } else {
          _activeCoupons.removeAt(activeIndex);
        }
      } else if (updatedCoupon.isActive) {
        _activeCoupons.insert(0, updatedCoupon);
      }

      // Update in my coupons
      final myIndex = _myCoupons.indexWhere((c) => c.id == couponId);
      if (myIndex != -1) {
        _myCoupons[myIndex] = updatedCoupon;
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error updating local coupon: $e');
    }
  }

  // Clear all data
  void clearData() {
    _activeCoupons.clear();
    _myCoupons.clear();
    _couponUsage.clear();
    _appliedCoupon = null;
    notifyListeners();
  }

  // Helper methods for coupon display
  String getCouponDisplayText(CouponModel coupon) {
    return '${coupon.title} - ${coupon.discountDisplayText}';
  }

  String getCouponValidityText(CouponModel coupon) {
    return coupon.validityPeriodText;
  }

  bool isCouponExpiringSoon(CouponModel coupon, {int daysThreshold = 7}) {
    if (coupon.isExpired) return false;
    final daysUntilExpiry = coupon.endDate.difference(DateTime.now()).inDays;
    return daysUntilExpiry <= daysThreshold;
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    if (loading) _clearError();
    notifyListeners();
  }

  void _setValidating(bool validating) {
    _isValidating = validating;
    if (validating) _clearError();
    notifyListeners();
  }

  void _setCreating(bool creating) {
    _isCreating = creating;
    if (creating) _clearError();
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _isLoading = false;
    _isValidating = false;
    _isCreating = false;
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
