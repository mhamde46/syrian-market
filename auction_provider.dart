import 'package:flutter/material.dart';

import 'auction_model.dart';
import 'auction_service.dart';

class AuctionProvider with ChangeNotifier {
  final AuctionService _auctionService = AuctionService();

  List<AuctionModel> _activeAuctions = [];
  List<AuctionModel> _endedAuctions = [];
  List<AuctionModel> _myAuctions = [];

  bool _isLoading = false;
  final bool _isLoadingMore = false;
  bool _isPlacingBid = false;
  String? _errorMessage;

  // Getters
  List<AuctionModel> get activeAuctions => _activeAuctions;
  List<AuctionModel> get endedAuctions => _endedAuctions;
  List<AuctionModel> get myAuctions => _myAuctions;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isPlacingBid => _isPlacingBid;
  String? get errorMessage => _errorMessage;

  // Helpers to update state
  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setPlacingBid(bool v) {
    _isPlacingBid = v;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // Load active auctions
  Future<void> loadActiveAuctions({bool refresh = false}) async {
    if (_isLoading) return;
    try {
      if (refresh) {
        _activeAuctions = [];
      }
      _setLoading(true);
      final result = await _auctionService.getActiveAuctions();
      _activeAuctions = result;
      _setError(null);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Load ended auctions
  Future<void> loadEndedAuctions({bool refresh = false}) async {
    if (_isLoading) return;
    try {
      if (refresh) _endedAuctions = [];
      _setLoading(true);
      final result = await _auctionService.getEndedAuctions();
      _endedAuctions = result;
      _setError(null);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Load auctions of the current seller
  Future<void> loadMyAuctions(String sellerId, {bool refresh = false}) async {
    if (_isLoading) return;
    try {
      if (refresh) _myAuctions = [];
      _setLoading(true);
      final result = await _auctionService.getSellerAuctions(sellerId);
      _myAuctions = result;
      _setError(null);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  // Place a bid
  Future<bool> placeBid({
    required String auctionId,
    required String bidderId,
    required String bidderName,
    required double bidAmount,
  }) async {
    if (_isPlacingBid) return false;
    try {
      _setPlacingBid(true);
      final success = await _auctionService.placeBid(
        auctionId: auctionId,
        bidderId: bidderId,
        bidderName: bidderName,
        bidAmount: bidAmount,
      );

      // Refresh auction locally if bid succeeded
      if (success) {
        final updated = await _auctionService.getAuction(auctionId);
        if (updated != null) {
          // update lists where this auction exists
          _replaceAuctionInList(_activeAuctions, updated);
          _replaceAuctionInList(_endedAuctions, updated);
          _replaceAuctionInList(_myAuctions, updated);
          notifyListeners();
        }
      }

      _setError(null);
      return success;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setPlacingBid(false);
    }
  }

  void _replaceAuctionInList(List<AuctionModel> list, AuctionModel updated) {
    final index = list.indexWhere((a) => a.id == updated.id);
    if (index >= 0) {
      list[index] = updated;
    }
  }

  // Clear error
  void clearError() {
    _setError(null);
  }
}
