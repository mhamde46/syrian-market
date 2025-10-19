import 'package:flutter/foundation.dart';
import 'rating_model.dart';
import 'rating_service.dart';

class RatingProvider with ChangeNotifier {
  final RatingService _ratingService = RatingService();

  List<RatingModel> _userRatings = [];
  List<RatingModel> _givenRatings = [];
  List<RatingModel> _recentRatings = [];
  UserRatingSummary? _userRatingSummary;

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  // Getters
  List<RatingModel> get userRatings => _userRatings;
  List<RatingModel> get givenRatings => _givenRatings;
  List<RatingModel> get recentRatings => _recentRatings;
  UserRatingSummary? get userRatingSummary => _userRatingSummary;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;

  // Load user ratings (ratings received by user)
  Future<void> loadUserRatings({
    required String userId,
    RatingType? type,
    bool refresh = false,
  }) async {
    try {
      if (refresh || _userRatings.isEmpty) {
        _setLoading(true);
      }

      _clearError();

      final ratings = await _ratingService.getUserRatings(
        userId: userId,
        type: type,
      );

      _userRatings = ratings;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Load ratings given by user
  Future<void> loadGivenRatings({
    required String userId,
    RatingType? type,
    bool refresh = false,
  }) async {
    try {
      if (refresh || _givenRatings.isEmpty) {
        _setLoading(true);
      }

      _clearError();

      final ratings = await _ratingService.getRatingsGivenByUser(
        userId: userId,
        type: type,
      );

      _givenRatings = ratings;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Load user rating summary
  Future<void> loadUserRatingSummary(String userId) async {
    try {
      _clearError();
      _userRatingSummary = await _ratingService.getUserRatingSummary(userId);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  // Load recent ratings
  Future<void> loadRecentRatings({RatingType? type}) async {
    try {
      _clearError();
      _recentRatings = await _ratingService.getRecentRatings(type: type);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading recent ratings: $e');
    }
  }

  // Add rating
  Future<bool> addRating({
    required String fromUserId,
    required String fromUserName,
    required String toUserId,
    required String toUserName,
    required RatingType type,
    required double rating,
    String? review,
    String? productId,
    String? productName,
    String? auctionId,
    String? transactionId,
    bool isVerified = false,
    Map<String, dynamic>? additionalInfo,
  }) async {
    try {
      _setSubmitting(true);
      _clearError();

      // Check if user can rate
      final canRate = await _ratingService.canUserRate(
        fromUserId: fromUserId,
        toUserId: toUserId,
        type: type,
        transactionId: transactionId,
        productId: productId,
      );

      if (!canRate) {
        throw 'لقد قمت بتقييم هذا المستخدم من قبل';
      }

      final ratingModel = RatingModel(
        id: '', // Will be set by the service
        fromUserId: fromUserId,
        fromUserName: fromUserName,
        toUserId: toUserId,
        toUserName: toUserName,
        type: type,
        rating: rating,
        review: review,
        productId: productId,
        productName: productName,
        auctionId: auctionId,
        transactionId: transactionId,
        isVerified: isVerified,
        additionalInfo: additionalInfo,
        createdAt: DateTime.now(),
      );

      final ratingId = await _ratingService.addRating(ratingModel);

      if (ratingId != null) {
        // Add to local list
        final newRating = ratingModel.copyWith(id: ratingId);
        _givenRatings.insert(0, newRating);

        // Update user rating summary if it's for the same user
        if (_userRatingSummary?.userId == toUserId) {
          await loadUserRatingSummary(toUserId);
        }

        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setSubmitting(false);
    }
  }

  // Update rating
  Future<bool> updateRating(
      String ratingId, Map<String, dynamic> updates) async {
    try {
      _setSubmitting(true);
      _clearError();

      await _ratingService.updateRating(ratingId, updates);

      // Update local lists
      final userIndex = _userRatings.indexWhere((r) => r.id == ratingId);
      if (userIndex != -1) {
        final updatedRating = await _ratingService.getRating(ratingId);
        if (updatedRating != null) {
          _userRatings[userIndex] = updatedRating;
        }
      }

      final givenIndex = _givenRatings.indexWhere((r) => r.id == ratingId);
      if (givenIndex != -1) {
        final updatedRating = await _ratingService.getRating(ratingId);
        if (updatedRating != null) {
          _givenRatings[givenIndex] = updatedRating;
        }
      }

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setSubmitting(false);
    }
  }

  // Delete rating
  Future<bool> deleteRating(String ratingId) async {
    try {
      _setSubmitting(true);
      _clearError();

      await _ratingService.deleteRating(ratingId);

      // Remove from local lists
      _userRatings.removeWhere((r) => r.id == ratingId);
      _givenRatings.removeWhere((r) => r.id == ratingId);
      _recentRatings.removeWhere((r) => r.id == ratingId);

      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setSubmitting(false);
    }
  }

  // Get product ratings
  Future<List<RatingModel>> getProductRatings(String productId) async {
    try {
      _clearError();
      return await _ratingService.getProductRatings(productId: productId);
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Check if user can rate
  Future<bool> canUserRate({
    required String fromUserId,
    required String toUserId,
    required RatingType type,
    String? transactionId,
    String? productId,
  }) async {
    try {
      _clearError();
      return await _ratingService.canUserRate(
        fromUserId: fromUserId,
        toUserId: toUserId,
        type: type,
        transactionId: transactionId,
        productId: productId,
      );
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  // Search ratings
  Future<List<RatingModel>> searchRatings({
    required String searchTerm,
    RatingType? type,
    double? minRating,
    double? maxRating,
  }) async {
    try {
      _clearError();
      return await _ratingService.searchRatings(
        searchTerm: searchTerm,
        type: type,
        minRating: minRating,
        maxRating: maxRating,
      );
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Get top rated users
  Future<List<UserRatingSummary>> getTopRatedUsers({
    RatingType? type,
    int limit = 10,
  }) async {
    try {
      _clearError();
      return await _ratingService.getTopRatedUsers(type: type, limit: limit);
    } catch (e) {
      _setError(e.toString());
      return [];
    }
  }

  // Get rating by ID
  Future<RatingModel?> getRating(String ratingId) async {
    try {
      _clearError();
      return await _ratingService.getRating(ratingId);
    } catch (e) {
      _setError(e.toString());
      return null;
    }
  }

  // Refresh all data for a user
  Future<void> refreshUserData(String userId) async {
    await Future.wait([
      loadUserRatings(userId: userId, refresh: true),
      loadGivenRatings(userId: userId, refresh: true),
      loadUserRatingSummary(userId),
    ]);
  }

  // Clear all data
  void clearData() {
    _userRatings.clear();
    _givenRatings.clear();
    _recentRatings.clear();
    _userRatingSummary = null;
    notifyListeners();
  }

  // Helper methods for star rating display
  List<bool> getStarRating(double rating) {
    List<bool> stars = [];
    for (int i = 1; i <= 5; i++) {
      stars.add(i <= rating.round());
    }
    return stars;
  }

  String getRatingDisplayText(double rating) {
    return '${rating.toStringAsFixed(1)} نجمة';
  }

  // Calculate average rating for a list of ratings
  double calculateAverageRating(List<RatingModel> ratings) {
    if (ratings.isEmpty) return 0.0;
    final total = ratings.fold<double>(0, (acc, rating) => acc + rating.rating);
    return total / ratings.length;
  }

  // Get rating distribution for a list of ratings
  Map<int, int> getRatingDistribution(List<RatingModel> ratings) {
    final distribution = <int, int>{};
    for (int i = 1; i <= 5; i++) {
      distribution[i] = ratings.where((r) => r.rating.round() == i).length;
    }
    return distribution;
  }

  // Helper methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    if (loading) _clearError();
    notifyListeners();
  }

  void _setSubmitting(bool submitting) {
    _isSubmitting = submitting;
    if (submitting) _clearError();
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _isLoading = false;
    _isSubmitting = false;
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
