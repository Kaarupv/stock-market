import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../models/stock_price.dart';
import '../models/historical_point.dart';

class StockApiService {
  final String baseUrl;

  StockApiService(this.baseUrl);

  Future<List<String>> getStocksList() async {
    final uri = Uri.parse('$baseUrl/stocks_list');
    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Failed to load stocks_list: ${res.statusCode}');
    }

    final List<dynamic> data = jsonDecode(res.body);
    return data.cast<String>();
  }

  Future<StockPrice> getExchangeRate(String symbol) async {
    final uri = Uri.parse('$baseUrl/exchange_rate/$symbol');
    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception(
        'Failed to load exchange_rate for $symbol: ${res.statusCode}',
      );
    }

    final Map<String, dynamic> json = jsonDecode(res.body);

    final dateStr = json['datetime'] as String;
    final date = HttpDate.parse(dateStr);

    return StockPrice(
      symbol: symbol,
      rate: (json['rate'] as num).toDouble(),
      datetime: date,
    );
  }

  Future<List<HistoricalPoint>> getHistory({
    required String symbol,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final start = startDate.toIso8601String().substring(0, 10);
    final end = endDate.toIso8601String().substring(0, 10);

    final uri = Uri.parse(
      '$baseUrl/hist/$symbol?start_date=$start&end_date=$end',
    );
    final res = await http.get(uri);

    if (res.statusCode != 200) {
      throw Exception('Failed to load history for $symbol: ${res.statusCode}');
    }

    final Map<String, dynamic> json = jsonDecode(res.body);
    final List<dynamic> values = json['values'];

    return values.map((item) {
      final m = item as Map<String, dynamic>;
      final dateStr = m['date'] as String;
      final date = HttpDate.parse(dateStr);

      return HistoricalPoint(date: date, close: (m['close'] as num).toDouble());
    }).toList();
  }
}
