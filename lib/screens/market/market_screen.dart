import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/market_provider.dart';
import '../../services/user_repository.dart';
import '../auth/auth_screen.dart';
import '../../providers/portfolio_provider.dart';
import '../wallet/wallet_screen.dart';
import '../stock_detail/stock_detail_screen.dart';
import '../../data/company_domains.dart';

class MarketScreen extends StatelessWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final prices = market.prices;
    final symbols = market.watchedSymbols;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Altria Market'),
        backgroundColor: Colors.black,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final repo = UserRepository();
              await repo.logout();
              if (context.mounted) {
                await context.read<PortfolioProvider>().reload();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const AuthScreen()),
                  (_) => false,
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.account_balance_wallet),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const WalletScreen()),
              );
            },
          ),
        ],
      ),
      body:
          prices.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: symbols.length,
                itemBuilder: (context, index) {
                  final symbol = symbols[index];
                  final price = prices[symbol]?.rate;

                  return GestureDetector(
                    onTap:
                        price == null
                            ? null
                            : () => _showTradeSheet(context, symbol, price),
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1E1E1E),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.white10,
                          backgroundImage:
                              companyDomains[symbol] != null
                                  ? NetworkImage(
                                    'https://logo.clearbit.com/${companyDomains[symbol]}',
                                  )
                                  : null,
                          child:
                              companyDomains[symbol] == null
                                  ? Text(
                                    symbol.substring(0, 1),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 18,
                                    ),
                                  )
                                  : null,
                        ),
                        title: Text(
                          symbol,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          price == null
                              ? 'Loading...'
                              : '\$${price.toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.chevron_right,
                            color: Colors.white54,
                          ),
                          onPressed:
                              price == null
                                  ? null
                                  : () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (_) => StockDetailScreen(
                                              symbol: symbol,
                                            ),
                                      ),
                                    );
                                  },
                        ),
                      ),
                    ),
                  );
                },
              ),
    );
  }

  void _showTradeSheet(
    BuildContext context,
    String symbol,
    double initialPrice,
  ) {
    final portfolioProvider = context.read<PortfolioProvider>();

    if (!portfolioProvider.isLoaded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Portfolio not loaded yet, try again in a moment.'),
        ),
      );
      return;
    }

    final qtyController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1C1C1C),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: _TradeSheetContent(
            symbol: symbol,
            initialPrice: initialPrice,
            qtyController: qtyController,
          ),
        );
      },
    );
  }
}

class _TradeSheetContent extends StatefulWidget {
  final String symbol;
  final double initialPrice;
  final TextEditingController qtyController;

  const _TradeSheetContent({
    required this.symbol,
    required this.initialPrice,
    required this.qtyController,
  });

  @override
  State<_TradeSheetContent> createState() => _TradeSheetContentState();
}

class _TradeSheetContentState extends State<_TradeSheetContent> {
  @override
  Widget build(BuildContext context) {
    final market = context.watch<MarketProvider>();
    final portfolioProvider = context.watch<PortfolioProvider>();

    if (!portfolioProvider.isLoaded) {
      return const SizedBox(
        height: 150,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    final portfolio = portfolioProvider.portfolio!;
    final latestPrice =
        market.prices[widget.symbol]?.rate ?? widget.initialPrice;

    final qty = int.tryParse(widget.qtyController.text) ?? 0;
    final cost = qty * latestPrice;

    final canAfford = qty > 0 && cost <= portfolio.cash;

    final holding = portfolio.holdings.where((h) => h.symbol == widget.symbol);
    final ownedQty = holding.isEmpty ? 0 : holding.first.quantity;
    final canSell = qty > 0 && qty <= ownedQty;

    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.symbol,
              style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text('Current price: \$${latestPrice.toStringAsFixed(2)}'),
            Text('Cash available: \$${portfolio.cash.toStringAsFixed(2)}'),
            if (ownedQty > 0) Text('You own: $ownedQty shares'),
            const SizedBox(height: 16),
            TextField(
              controller: widget.qtyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Text('Total: \$${cost.toStringAsFixed(2)}'),
            if (qty > 0 && !canAfford)
              const Text(
                'Insufficient balance',
                style: TextStyle(color: Colors.red),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed:
                        canAfford
                            ? () {
                              portfolioProvider.buy(
                                widget.symbol,
                                qty,
                                latestPrice,
                              );
                              Navigator.pop(context);
                            }
                            : null,
                    child: const Text('Buy'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    onPressed:
                        canSell
                            ? () {
                              portfolioProvider.sell(
                                widget.symbol,
                                qty,
                                latestPrice,
                              );
                              Navigator.pop(context);
                            }
                            : null,
                    child: const Text('Sell'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
