class Holding {
  String symbol;
  int quantity;
  double averagePrice;

  Holding({
    required this.symbol,
    required this.quantity,
    required this.averagePrice,
  });

  factory Holding.fromJson(Map<String, dynamic> json) {
    return Holding(
      symbol: json['symbol'] as String,
      quantity: json['quantity'] as int,
      averagePrice: (json['averagePrice'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'quantity': quantity,
      'averagePrice': averagePrice,
    };
  }
}
