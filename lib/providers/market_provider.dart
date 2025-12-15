import 'dart:async';
import 'package:flutter/foundation.dart';

import '../models/stock_price.dart';
import '../services/stock_api_service.dart';

class MarketProvider extends ChangeNotifier {
  final StockApiService api;
  final List<String> watchedSymbols;

  Map<String, StockPrice> _prices = {};
  Map<String, StockPrice> get prices => _prices;

  Timer? _timer;
  bool _updating = false;

  MarketProvider({required this.api, required this.watchedSymbols});

  void start() {
    _timer ??= Timer.periodic(const Duration(milliseconds: 200), (_) {
      _updatePrices();
    });
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  Future<void> _updatePrices() async {
    if (_updating) return;
    _updating = true;

    try {
      final futures = watchedSymbols.map(api.getExchangeRate).toList();
      final results = await Future.wait(futures);
      _prices = {for (var p in results) p.symbol: p};
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error updating prices: $e');
      }
    } finally {
      _updating = false;
    }
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
