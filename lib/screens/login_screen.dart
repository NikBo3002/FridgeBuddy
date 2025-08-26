import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:fridge_buddy/l10n/app_localizations.dart';
import '../services/auth_service.dart';
import 'home_screen.dart'; // Updated to use HomeScreen instead of FridgeScreen directly

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLogin = true;
  String _errorMessage = '';
  String _passwordWarning = '';

  void _switchAuthMode() {
    setState(() {
      _isLogin = !_isLogin;
      _errorMessage = '';
      _passwordWarning = ''; // Clear warning when switching modes
    });
  }

  Future<void> _submit() async {
    setState(() {
      _errorMessage = '';
      _passwordWarning = '';
    });

    // Check password length before submission
    if (!_isLogin && _passwordController.text.length < 6) {
      setState(
        () => _passwordWarning = AppLocalizations.translate('passwordLength', context) ?? 'Password must be at least 6 characters long.',
      );
      return;
    }

    try {
      if (_isLogin) {
        final userCredential = await _authService.signInWithEmail(
          _emailController.text,
          _passwordController.text,
        );
        if (userCredential != null) {
          _navigateAfterLogin();
        }
      } else {
        final userCredential = await _authService.createUserWithEmail(
          _emailController.text,
          _passwordController.text,
        );
        if (userCredential != null) {
          _navigateAfterLogin();
        }
      }
    } catch (e) {
      setState(
        () => _errorMessage = AppLocalizations.translate('authenticationFailed', context) ?? 'Authentication failed. Please try again.',
      );
    }
  }

  void _navigateAfterLogin() {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blue, Colors.white],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _isLogin
                    ? AppLocalizations.translate('login', context) ?? 'Login'
                    : AppLocalizations.translate('signUp', context) ?? 'Sign Up',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.translate('email', context) ?? 'Email',
                  labelStyle: const TextStyle(color: Colors.white),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(100.0)),
                    borderSide: BorderSide(color: Colors.white, width: 2.0),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(100.0)),
                    borderSide: BorderSide(color: Colors.white, width: 2.0),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),
             TextField(
                controller: _passwordController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.translate('password', context) ?? 'Password',
                  labelStyle: const TextStyle(color: Colors.white),
                  enabledBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(100.0)),
                    borderSide: BorderSide(color: Colors.white, width: 2.0),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(100.0)),
                    borderSide: BorderSide(color: Colors.white, width: 2.0),
                  ),
                ),
                obscureText: true,
              ),
              if (!_isLogin && _passwordWarning.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    _passwordWarning,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _submit,
                child: Text(
                  _isLogin
                      ? AppLocalizations.translate('login', context) ?? 'Login'
                      : AppLocalizations.translate('signUp', context) ?? 'Sign Up',
                ),
              ),
              TextButton(
                onPressed: _switchAuthMode,
                child: Text(
                  _isLogin
                      ? AppLocalizations.translate('needAccount', context) ?? 'Need an account? Sign Up'
                      : AppLocalizations.translate('haveAccount', context) ?? 'Have an account? Login',
                ),
              ),
              if (_errorMessage.isNotEmpty)
                Text(_errorMessage, style: const TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
