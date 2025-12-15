import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../services/stock_api_service.dart';
import '../../models/historical_point.dart';
import '../../providers/market_provider.dart';

enum TimeRange { week, month, threeMonths, sixMonths, year, max }

class StockDetailScreen extends StatefulWidget {
  final String symbol;

  const StockDetailScreen({super.key, required this.symbol});

  @override
  State<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends State<StockDetailScreen> {
  late Future<List<HistoricalPoint>> _futureHistory;
  TimeRange _range = TimeRange.year;

  @override
  void initState() {
    super.initState();
    _futureHistory = _loadHistory();
  }

  Future<List<HistoricalPoint>> _loadHistory() {
    final api = context.read<StockApiService>();

    final now = DateTime.now();
    DateTime start;

    switch (_range) {
      case TimeRange.week:
        start = now.subtract(const Duration(days: 7));
        break;
      case TimeRange.month:
        start = now.subtract(const Duration(days: 30));
        break;
      case TimeRange.threeMonths:
        start = now.subtract(const Duration(days: 90));
        break;
      case TimeRange.sixMonths:
        start = now.subtract(const Duration(days: 180));
        break;
      case TimeRange.year:
        start = now.subtract(const Duration(days: 365));
        break;
      case TimeRange.max:
        start = DateTime(1900, 1, 1);
        break;
    }

    return api.getHistory(
      symbol: widget.symbol,
      startDate: start,
      endDate: now,
    );
  }

  void _changeRange(TimeRange range) {
    setState(() {
      _range = range;
      _futureHistory = _loadHistory();
    });
  }

  String _labelForRange(TimeRange r) {
    switch (r) {
      case TimeRange.week:
        return '1W';
      case TimeRange.month:
        return '1M';
      case TimeRange.threeMonths:
        return '3M';
      case TimeRange.sixMonths:
        return '6M';
      case TimeRange.year:
        return '1Y';
      case TimeRange.max:
        return 'MAX';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.symbol} – Details'),
        backgroundColor: Colors.black,
      ),
      backgroundColor: const Color(0xFF121212),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Consumer<MarketProvider>(
              builder: (_, market, __) {
                final price = market.prices[widget.symbol]?.rate;
                if (price == null) {
                  return const SizedBox.shrink();
                }
                return Text(
                  'Current price: \$${price.toStringAsFixed(2)}',
                  style: const TextStyle(fontSize: 18, color: Colors.white),
                );
              },
            ),
            const SizedBox(height: 8),
            const Text(
              'Historical data',
              style: TextStyle(fontSize: 16, color: Colors.white70),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children:
                  TimeRange.values.map((r) {
                    final selected = r == _range;
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2),
                        child: FilledButton.tonal(
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            backgroundColor:
                                selected
                                    ? Colors.blueAccent
                                    : const Color(0xFF1E1E1E),
                          ),
                          onPressed: () => _changeRange(r),
                          child: Text(
                            _labelForRange(r),
                            style: TextStyle(
                              fontSize: 12,
                              color: selected ? Colors.white : Colors.white70,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: FutureBuilder<List<HistoricalPoint>>(
                future: _futureHistory,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.redAccent),
                      ),
                    );
                  }
                  final data = snapshot.data ?? [];
                  if (data.isEmpty) {
                    return const Center(
                      child: Text(
                        'No historical data.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    );
                  }

                  data.sort((a, b) => a.date.compareTo(b.date));

                  final spots = <FlSpot>[];
                  for (int i = 0; i < data.length; i++) {
                    spots.add(FlSpot(i.toDouble(), data[i].close));
                  }

                  final minY = data
                      .map((e) => e.close)
                      .reduce((a, b) => a < b ? a : b);
                  final maxY = data
                      .map((e) => e.close)
                      .reduce((a, b) => a > b ? a : b);

                  return LineChart(
                    LineChartData(
                      minX: 0,
                      maxX: (spots.length - 1).toDouble(),
                      minY: minY * 0.98,
                      maxY: maxY * 1.02,
                      lineTouchData: LineTouchData(
                        enabled: true,
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots
                                .map((touchedSpot) {
                                  final index = touchedSpot.spotIndex;
                                  if (index < 0 || index >= data.length) {
                                    return null;
                                  }
                                  final point = data[index];
                                  final d = point.date;
                                  final dateStr =
                                      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                                  return LineTooltipItem(
                                    '$dateStr\n\$${point.close.toStringAsFixed(2)}',
                                    const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  );
                                })
                                .whereType<LineTooltipItem>()
                                .toList();
                          },
                        ),
                      ),
                      gridData: FlGridData(show: true),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 32,
                            interval:
                                (spots.length / 4)
                                    .clamp(1, spots.length)
                                    .toDouble(),
                            getTitlesWidget: (value, meta) {
                              final index = value.toInt();
                              if (index < 0 || index >= data.length) {
                                return const SizedBox.shrink();
                              }
                              final d = data[index].date;
                              final dateStr =
                                  '${d.month.toString().padLeft(2, '0')}/${d.day.toString().padLeft(2, '0')}';
                              final yearStr = (d.year % 100).toString().padLeft(
                                2,
                                '0',
                              );
                              return Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    dateStr,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: Colors.white70,
                                    ),
                                  ),
                                  Text(
                                    yearStr,
                                    style: const TextStyle(
                                      fontSize: 9,
                                      color: Colors.white54,
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: true),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          dotData: FlDotData(show: false),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
