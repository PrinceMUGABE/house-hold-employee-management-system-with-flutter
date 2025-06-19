import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:developer';
import '../auth_service.dart';
import '../../models/user_role.dart';
import '../login.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final AuthService _authService = AuthService();

  // State variables
  bool _isLoading = true;
  UserRole? _userRole;
  String? _email;
  bool _isEmailVerified = false;
  DateTime? _accountCreatedDate;
  String? _userId;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      setState(() => _isLoading = true);

      final user = _authService.currentUser;
      if (user == null) {
        _showErrorSnackBar('No user logged in');
        return;
      }

      // Get user role and basic data
      final role = await _authService.getCurrentUserRole();
      final userData = await _authService.getCurrentUserData();

      setState(() {
        _userRole = role;
        _email = user.email;
        _isEmailVerified = user.emailVerified;
        _userId = user.uid;
        _accountCreatedDate = user.metadata.creationTime;
      });
    } catch (e) {
      log('Error loading user data: $e');
      _showErrorSnackBar('Failed to load profile data');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendEmailVerification() async {
    try {
      await _authService.sendEmailVerification();
      _showSuccessSnackBar('Verification email sent');
    } catch (e) {
      _showErrorSnackBar(e.toString());
    }
  }

  Future<void> _checkEmailVerification() async {
    final isVerified = await _authService.checkEmailVerification();
    setState(() => _isEmailVerified = isVerified);

    if (isVerified) {
      _showSuccessSnackBar('Email verified successfully');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSignOutDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sign Out'),
          content: const Text('Are you sure you want to sign out?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop(); // Close the dialog first
                await _signOut(); // Then perform sign out
              },
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _signOut() async {
    try {
      await _authService.signout();
      if (!mounted) return;

      // Add a small delay to ensure all cleanup completes
      await Future.delayed(const Duration(milliseconds: 200));

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginPage()),
        (Route<dynamic> route) => false,
      );
    } catch (e, stack) {
      log('Sign out error', error: e, stackTrace: stack);
      if (mounted) {
        _showErrorSnackBar('Failed to sign out: ${e.toString()}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _showSignOutDialog,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProfileHeader(),
                  const SizedBox(height: 24),
                  _buildAccountInfoSection(),
                  const SizedBox(height: 24),
                  _buildEmailVerificationSection(),
                ],
              ),
            ),
    );
  }

  Widget _buildProfileHeader() {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Theme.of(context).primaryColor,
              child: Text(
                _email?[0].toUpperCase() ?? 'U',
                style: const TextStyle(fontSize: 36, color: Colors.white),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _email ?? 'Unknown User',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Chip(
              label: Text(_userRole?.displayName ?? 'Unknown Role'),
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAccountInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Account Information',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              icon: Icons.email,
              label: 'Email',
              value: _email ?? 'Not available',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.person_outline,
              label: 'Role',
              value: _userRole?.displayName ?? 'Unknown',
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.fingerprint,
              label: 'User ID',
              value: _userId ?? 'Not available',
              isMonospace: true,
            ),
            const SizedBox(height: 12),
            _buildInfoRow(
              icon: Icons.calendar_today,
              label: 'Account Created',
              value: _accountCreatedDate != null
                  ? '${_accountCreatedDate!.day}/${_accountCreatedDate!.month}/${_accountCreatedDate!.year}'
                  : 'Not available',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool isMonospace = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: isMonospace
                    ? Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontFamily: 'monospace',
                        fontSize: 12,
                      )
                    : Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEmailVerificationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Email Verification',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  _isEmailVerified ? Icons.verified : Icons.warning,
                  color: _isEmailVerified ? Colors.green : Colors.orange,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _isEmailVerified
                        ? 'Your email is verified'
                        : 'Your email is not verified',
                    style: TextStyle(
                      color: _isEmailVerified ? Colors.green : Colors.orange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            if (!_isEmailVerified) ...[
              const SizedBox(height: 12),
              Text(
                'Please verify your email to access all features.',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _sendEmailVerification,
                    icon: const Icon(Icons.send),
                    label: const Text('Send Verification Email'),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: _checkEmailVerification,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Check Status'),
                  ),
                ],
              ),
            ] else ...[
              const SizedBox(height: 12),
              Text(
                'Thank you for verifying your email address!',
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: Colors.green[600]),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
