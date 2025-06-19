import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get screen dimensions
    final screenSize = MediaQuery.of(context).size;
    
    return Scaffold(
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Color(0xFF2563eb),
          statusBarIconBrightness: Brightness.light,
        ),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF3b82f6),
                Color(0xFF1d4ed8),
                Color(0xFF2563eb),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Decorative circles
              Positioned(
                top: -50,
                right: -50,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.1),
                  ),
                ),
              ),
              Positioned(
                bottom: -30,
                left: -30,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.08),
                  ),
                ),
              ),
              
              // Main content
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 60),
                      
                      // Header Section
                      _buildHeaderSection(),
                      
                      const SizedBox(height: 40),
                      
                      // Content Section
                      Expanded(
                        child: _buildContentSection(),
                      ),
                      
                      // Buttons Section
                      _buildButtonSection(context),
                      
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Column(
      children: [
        // Logo
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withOpacity(0.2),
            border: Border.all(
              color: Colors.white.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: const Center(
            child: Text(
              '🏠',
              style: TextStyle(fontSize: 36),
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // App Name
        const Text(
          'HouseHelp',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 4),
        
        // Tagline
        Text(
          'Professional Domestic Services',
          style: TextStyle(
            fontSize: 16,
            color: Colors.white.withOpacity(0.8),
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildContentSection() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Feature Container
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildFeatureItem('✨', 'Trusted & Verified'),
            const SizedBox(width: 24),
            _buildFeatureItem('📱', 'Easy Booking'),
            const SizedBox(width: 24),
            _buildFeatureItem('💳', 'Secure Payments'),
          ],
        ),
        
        const SizedBox(height: 32),
        
        // Welcome Title
        const Text(
          'Connect with Quality\nDomestic Services',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            height: 1.2,
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: 16),
        
        // Welcome Subtitle
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(
            'Whether you need help at home or want to offer your services, we make it simple, safe, and reliable.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white.withOpacity(0.8),
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureItem(String icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            icon,
            style: const TextStyle(fontSize: 24),
          ),
          const SizedBox(height: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildButtonSection(BuildContext context) {
    return Column(
      children: [
        // Primary Button - Find Help
        _buildCustomButton(
          onPressed: () {
            // Navigate to Register with userType: 'household'
            _navigateToRegister(context, 'household');
          },
          backgroundColor: Colors.white,
          icon: '🏡',
          title: 'Find Help',
          subtitle: 'I need domestic services',
          titleColor: const Color(0xFF1e40af),
          subtitleColor: const Color(0xFF64748b),
        ),
        
        const SizedBox(height: 16),
        
        // Secondary Button - Offer Services
        _buildCustomButton(
          onPressed: () {
            // Navigate to Register with userType: 'worker'
            _navigateToRegister(context, 'worker');
          },
          backgroundColor: Colors.white.withOpacity(0.9),
          icon: '💼',
          title: 'Offer Services',
          subtitle: 'I provide domestic help',
          titleColor: const Color(0xFF1e40af),
          subtitleColor: const Color(0xFF64748b),
        ),
        
        const SizedBox(height: 24),
        
        // Login Link
        GestureDetector(
          onTap: () {
            // Navigate to Login
            _navigateToLogin(context);
          },
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Already have an account? ',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 16,
                  ),
                ),
                const Text(
                  'Sign In',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCustomButton({
    required VoidCallback onPressed,
    required Color backgroundColor,
    required String icon,
    required String title,
    required String subtitle,
    required Color titleColor,
    required Color subtitleColor,
  }) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            offset: const Offset(0, 2),
            blurRadius: 3.84,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Text(
                  icon,
                  style: const TextStyle(fontSize: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: subtitleColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _navigateToRegister(BuildContext context, String userType) {
    Navigator.pushNamed(
      context, 
      '/register', 
      arguments: {'userType': userType}
    );
  }

  void _navigateToLogin(BuildContext context) {

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigate to Login')),
    );
  }
}

