import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/portfolio_provider.dart';
import '../../providers/market_provider.dart';
import '../../services/user_repository.dart';
import '../../data/company_domains.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final portfolioProvider = context.watch<PortfolioProvider>();
    final market = context.watch<MarketProvider>();

    if (!portfolioProvider.isLoaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final portfolio = portfolioProvider.portfolio!;
    final prices = market.prices;

    double holdingsValue = 0;
    for (final h in portfolio.holdings) {
      final price = prices[h.symbol]?.rate ?? 0;
      holdingsValue += price * h.quantity;
    }

    final totalValue = portfolio.cash + holdingsValue;

    return FutureBuilder<String?>(
      future: UserRepository().getCurrentUserEmail(),
      builder: (context, snapshot) {
        final email = snapshot.data ?? 'Unknown';

        return Scaffold(
          appBar: AppBar(
            title: const Text('Wallet'),
            backgroundColor: Colors.black,
          ),
          backgroundColor: const Color(0xFF121212),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    'Logged in as:\n$email',
                    style: const TextStyle(color: Colors.white70, fontSize: 15),
                  ),
                ),

                const SizedBox(height: 16),

                // PORTFOLIO SUMMARY CARD
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1E1E),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _infoRow('Cash', portfolio.cash),
                      const SizedBox(height: 6),
                      _infoRow('Holdings Value', holdingsValue),
                      const SizedBox(height: 6),
                      const Divider(color: Colors.white24),
                      const SizedBox(height: 6),
                      _infoRow('Total Portfolio Value', totalValue, big: true),
                    ],
                  ),
                ),

                const SizedBox(height: 20),
                const Text(
                  "Your Stocks",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),

                Expanded(
                  child:
                      portfolio.holdings.isEmpty
                          ? const Center(
                            child: Text(
                              'No holdings yet',
                              style: TextStyle(color: Colors.white38),
                            ),
                          )
                          : ListView.builder(
                            itemCount: portfolio.holdings.length,
                            itemBuilder: (context, i) {
                              final h = portfolio.holdings[i];
                              final price = prices[h.symbol]?.rate ?? 0;
                              final value = price * h.quantity;
                              final avg = h.averagePrice;
                              final pl = (price - avg) * h.quantity;
                              final plColor =
                                  pl >= 0
                                      ? Colors.greenAccent
                                      : Colors.redAccent;

                              return Card(
                                color: const Color(0xFF1C1C1C),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: Colors.white12,
                                    backgroundImage:
                                        companyDomains[h.symbol] != null
                                            ? NetworkImage(
                                              'https://logo.clearbit.com/${companyDomains[h.symbol]}',
                                            )
                                            : null,
                                    child:
                                        companyDomains[h.symbol] == null
                                            ? Text(
                                              h.symbol.substring(0, 1),
                                              style: const TextStyle(
                                                color: Colors.white70,
                                              ),
                                            )
                                            : null,
                                  ),
                                  title: Text(
                                    h.symbol,
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                  subtitle: Text(
                                    '${h.quantity} shares @ \$${avg.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Colors.white54,
                                    ),
                                  ),
                                  trailing: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '\$${value.toStringAsFixed(2)}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        '${pl >= 0 ? '+' : ''}\$${pl.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          color: plColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _infoRow(String label, double value, {bool big = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        Text(
          '\$${value.toStringAsFixed(2)}',
          style: TextStyle(
            color: Colors.white,
            fontSize: big ? 20 : 16,
            fontWeight: big ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
