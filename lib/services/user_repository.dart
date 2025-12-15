import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/portfolio.dart';

class UserRepository {
  static const _usersKey = 'users';
  static const _currentUserKey = 'current_user';

  Future<List<Map<String, dynamic>>> _loadUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_usersKey);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  Future<void> _saveUsers(List<Map<String, dynamic>> users) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
  }

  String _portfolioKeyForEmail(String email) => 'portfolio_$email';

  Future<bool> signup(String email, String password) async {
    final users = await _loadUsers();

    if (users.any((u) => u['email'] == email)) {
      return false;
    }

    users.add({'email': email, 'password': password});
    await _saveUsers(users);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, email);

    final portfolio = Portfolio(cash: 1000000.0, holdings: []);
    await prefs.setString(
      _portfolioKeyForEmail(email),
      jsonEncode(portfolio.toJson()),
    );

    return true;
  }

  Future<bool> login(String email, String password) async {
    final users = await _loadUsers();
    final match = users.firstWhere(
      (u) => u['email'] == email && u['password'] == password,
      orElse: () => {},
    );

    if (match.isEmpty) return false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentUserKey, email);
    return true;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
  }

  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey) != null;
  }

  Future<String?> getCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  Future<Portfolio> loadPortfolio() async {
    final prefs = await SharedPreferences.getInstance();
    final email = await getCurrentUserEmail();

    if (email == null) {
      return Portfolio(cash: 0.0, holdings: []);
    }

    final key = _portfolioKeyForEmail(email);
    final jsonStr = prefs.getString(key);

    if (jsonStr == null) {
      final p = Portfolio(cash: 1000000.0, holdings: []);
      await prefs.setString(key, jsonEncode(p.toJson()));
      return p;
    }

    return Portfolio.fromJson(jsonDecode(jsonStr));
  }

  Future<void> savePortfolio(Portfolio portfolio) async {
    final prefs = await SharedPreferences.getInstance();
    final email = await getCurrentUserEmail();
    if (email == null) return;

    final key = _portfolioKeyForEmail(email);
    await prefs.setString(key, jsonEncode(portfolio.toJson()));
  }
}
