import 'holding.dart';

class Portfolio {
  double cash;
  List<Holding> holdings;

  Portfolio({required this.cash, required this.holdings});

  Map<String, dynamic> toJson() => {
    'cash': cash,
    'holdings': holdings.map((h) => h.toJson()).toList(),
  };

  factory Portfolio.fromJson(Map<String, dynamic> json) {
    return Portfolio(
      cash: (json['cash'] as num).toDouble(),
      holdings:
          (json['holdings'] as List<dynamic>)
              .map((item) => Holding.fromJson(item))
              .toList(),
    );
  }
}
