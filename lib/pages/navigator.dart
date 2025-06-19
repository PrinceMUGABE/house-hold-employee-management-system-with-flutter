import 'package:flutter/material.dart';
import './login.dart';
import './signup.dart';

class AuthWrapper extends StatefulWidget {
  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool _showLoginPage = true;

  void _togglePages() {
    setState(() {
      _showLoginPage = !_showLoginPage;
    });
  }

  void _navigateToHomePage() {
    // Navigate to your home page here
    // For now, just show a simple dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Success'),
        content: Text('Successfully logged in!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_showLoginPage) {
      return LoginPage(
        onRegisterPressed: _togglePages,
        onLoginSuccess: _navigateToHomePage,
      );
    } else {
      return RegisterPage(
        onLoginPressed: _togglePages,
      );
    }
  }
}