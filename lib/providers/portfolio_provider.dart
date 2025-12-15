// lib/providers/portfolio_provider.dart
import 'package:flutter/foundation.dart';

import '../models/portfolio.dart';
import '../models/holding.dart';
import '../services/user_repository.dart';

class PortfolioProvider extends ChangeNotifier {
  final UserRepository repo;
  Portfolio? _portfolio;

  PortfolioProvider(this.repo) {
    _init();
  }

  Future<void> _init() async {
    _portfolio = await repo.loadPortfolio();
    notifyListeners();
  }

  Future<void> reload() async {
    _portfolio = await repo.loadPortfolio();
    notifyListeners();
  }

  Portfolio? get portfolio => _portfolio;
  bool get isLoaded => _portfolio != null;

  void buy(String symbol, int quantity, double price) {
    if (_portfolio == null) return;

    final cost = quantity * price;
    if (_portfolio!.cash < cost) return;

    _portfolio!.cash -= cost;

    final existingIndex = _portfolio!.holdings.indexWhere(
      (h) => h.symbol == symbol,
    );

    if (existingIndex == -1) {
      _portfolio!.holdings.add(
        Holding(symbol: symbol, quantity: quantity, averagePrice: price),
      );
    } else {
      final h = _portfolio!.holdings[existingIndex];

      final totalExistingCost = h.averagePrice * h.quantity;
      final totalNewCost = totalExistingCost + cost;
      final newTotalQty = h.quantity + quantity;

      h.quantity = newTotalQty;
      h.averagePrice = totalNewCost / newTotalQty;
    }

    repo.savePortfolio(_portfolio!);
    notifyListeners();
  }

  void sell(String symbol, int quantity, double price) {
    if (_portfolio == null) return;

    final existingIndex = _portfolio!.holdings.indexWhere(
      (h) => h.symbol == symbol,
    );
    if (existingIndex == -1) return;

    final holding = _portfolio!.holdings[existingIndex];

    if (holding.quantity < quantity) return;

    holding.quantity -= quantity;
    _portfolio!.cash += quantity * price;

    if (holding.quantity == 0) {
      _portfolio!.holdings.removeAt(existingIndex);
    }

    repo.savePortfolio(_portfolio!);
    notifyListeners();
  }
}
