// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'services/stock_api_service.dart';
import 'services/user_repository.dart';
import 'providers/market_provider.dart';
import 'providers/portfolio_provider.dart';
import 'screens/auth/auth_screen.dart';

void main() {
  const baseUrl = 'http://192.168.8.10:5001'; // your PC IP + port
  final api = StockApiService(baseUrl);

  const watched = [
    'BSET',
    'WEYS',
    'AFL',
    'AP',
    'OII',
    'CCK',
    'GGG',
    'ACU',
    'UVV',
    'MO',
    'FRT',
    'CBSH',
    'RAD',
    'BRT',
    'COKE',
    'FL',
    'PGR',
    'PFE',
    'MDT',
    'NEE',
  ];

  runApp(MyApp(api: api, watched: watched));
}

class MyApp extends StatelessWidget {
  final StockApiService api;
  final List<String> watched;

  const MyApp({super.key, required this.api, required this.watched});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<StockApiService>.value(value: api),
        ChangeNotifierProvider(
          create:
              (_) => MarketProvider(api: api, watchedSymbols: watched)..start(),
        ),
        ChangeNotifierProvider(
          create: (_) => PortfolioProvider(UserRepository()),
        ),
      ],
      child: MaterialApp(
        title: 'Stock Market Sim',
        theme: ThemeData.dark(),
        home: const AuthScreen(),
      ),
    );
  }
}
