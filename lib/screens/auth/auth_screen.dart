import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/user_repository.dart';
import '../../providers/portfolio_provider.dart';
import '../market/market_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoginMode = true;
  bool _loading = true;
  String? _error;

  late final UserRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = UserRepository();
    _checkAutoLogin();
  }

  Future<void> _checkAutoLogin() async {
    final loggedIn = await _repo.isLoggedIn();
    if (!mounted) return;

    if (loggedIn) {
      _goToMarket();
    } else {
      setState(() {
        _loading = false;
      });
    }
  }

  void _goToMarket() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MarketScreen()),
    );
  }

  Future<void> _handleSubmit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        _error = 'Please enter email and password';
      });
      return;
    }

    setState(() {
      _error = null;
      _loading = true;
    });

    try {
      if (_isLoginMode) {
        final ok = await _repo.login(email, password);
        if (!ok) {
          setState(() {
            _error = 'Invalid email or password';
            _loading = false;
          });
          return;
        }
      } else {
        final ok = await _repo.signup(email, password);
        if (!ok) {
          setState(() {
            _error = 'User already exists';
            _loading = false;
          });
          return;
        }
      }

      final portfolioProvider = context.read<PortfolioProvider>();
      await portfolioProvider.reload();

      if (!mounted) return;
      _goToMarket();
    } catch (e) {
      setState(() {
        _error = 'Error: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: Text(_isLoginMode ? 'Login' : 'Sign Up')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _handleSubmit,
              child: Text(_isLoginMode ? 'Login' : 'Sign Up'),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  _isLoginMode = !_isLoginMode;
                });
              },
              child: Text(
                _isLoginMode
                    ? "Don't have an account? Sign up"
                    : "Already have an account? Login",
              ),
            ),
          ],
        ),
      ),
    );
  }
}
