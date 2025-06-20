import 'dart:developer';
import 'package:employement_management_app/pages/login.dart';
import 'package:flutter/material.dart';
import 'package:employement_management_app/components/my_button.dart';
import 'package:employement_management_app/components/my_textfield.dart';
import '../models/user_role.dart' as models; // Use prefix for models
import 'auth_service.dart'; // Import your AuthService

class RegisterPage extends StatefulWidget {
  final VoidCallback? onLoginPressed;

  const RegisterPage({super.key, this.onLoginPressed});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final AuthService _authService = AuthService();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;
  String? _successMessage;
  models.UserRole? _selectedRole; // Use the prefixed version

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    log("Register button pressed");
    log("Selected role: ${_selectedRole?.displayName}");
    log("Email: ${_emailController.text.trim()}");

    if (_formKey.currentState!.validate() && _selectedRole != null) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _successMessage = null;
      });

      try {
        log("Starting registration process...");

        final user = await _authService.createUserWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text,
          _selectedRole!,
        );

        // Fix: Check if user is NOT null (successful registration)
        if (user != null) {
          log("Registration successful for user: ${user.uid}");

          // Verify the role was saved correctly
          final savedRole = await _authService.getCurrentUserRole();
          log(
            "Role verification after registration: ${savedRole?.displayName}",
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(
                  "Account created successfully! Please login to continue.",
                ),
              ),
            );

            setState(() {
              _successMessage = "Account created successfully!";
              _isLoading = false;
            });

            // Navigate to login page
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => LoginPage()),
            );
          }
        } else {
          // This should rarely happen since exceptions would be thrown
          log("Registration returned null user");
          if (mounted) {
            setState(() {
              _errorMessage = "Registration failed. Please try again.";
              _isLoading = false;
            });
          }
        }
      } catch (e) {
        log("Registration error: $e");
        if (mounted) {
          setState(() {
            _errorMessage = e.toString();
            _isLoading = false;
          });
        }
      }
    } else if (_selectedRole == null) {
      log("No role selected");
      setState(() {
        _errorMessage = "Please select a user role";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 60),
                // Logo and Title
                Column(
                  children: [
                    Icon(
                      Icons.person_add_rounded,
                      size: 80,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Create Account",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                    Text(
                      "Join us today",
                      style: TextStyle(
                        fontSize: 16,
                        color: colorScheme.onSurface.withOpacity(0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Debug info (remove in production)
                if (_selectedRole != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade200),
                    ),
                    child: Text(
                      "Debug: Selected role = ${_selectedRole!.displayName}",
                      style: TextStyle(
                        color: Colors.blue.shade700,
                        fontSize: 12,
                      ),
                    ),
                  ),

                // Error Message
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: Colors.red.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Success Message
                if (_successMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.green.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Colors.green.shade700,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _successMessage!,
                            style: TextStyle(
                              color: Colors.green.shade700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                // User Role Selection
                Container(
                  padding: const EdgeInsets.all(16),
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: colorScheme.outline.withOpacity(0.3),
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Select Your Role",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<models.UserRole>(
                              title: Text(
                                models.UserRole.houseHolder.displayName,
                                style: TextStyle(fontSize: 14),
                              ),
                              subtitle: Text(
                                models.UserRole.houseHolder.description,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                ),
                              ),
                              value: models.UserRole.houseHolder,
                              groupValue: _selectedRole,
                              onChanged: (models.UserRole? value) {
                                log(
                                  "House Holder role selected: ${value?.displayName}",
                                );
                                setState(() {
                                  _selectedRole = value;
                                  _errorMessage = null;
                                });
                              },
                              activeColor: colorScheme.primary,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: RadioListTile<models.UserRole>(
                              title: Text(
                                models.UserRole.houseHelper.displayName,
                                style: TextStyle(fontSize: 14),
                              ),
                              subtitle: Text(
                                models.UserRole.houseHelper.description,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onSurface.withOpacity(0.6),
                                ),
                              ),
                              value: models.UserRole.houseHelper,
                              groupValue: _selectedRole,
                              onChanged: (models.UserRole? value) {
                                log(
                                  "House Helper role selected: ${value?.displayName}",
                                );
                                setState(() {
                                  _selectedRole = value;
                                  _errorMessage = null;
                                });
                              },
                              activeColor: colorScheme.primary,
                              contentPadding: EdgeInsets.zero,
                            ),
                          ),
                        ],
                      ),

                      // Row(
                      //   children: [
                      //     Expanded(
                      //       child: RadioListTile<models.UserRole>(
                      //         title: Text(
                      //           models.UserRole.admin.displayName,
                      //           style: TextStyle(fontSize: 14),
                      //         ),
                      //         subtitle: Text(
                      //           models.UserRole.admin.description,
                      //           style: TextStyle(
                      //             fontSize: 12,
                      //             color: colorScheme.onSurface.withOpacity(0.6),
                      //           ),
                      //         ),
                      //         value: models.UserRole.admin,
                      //         groupValue: _selectedRole,
                      //         onChanged: (models.UserRole? value) {
                      //           log(
                      //             "Admin role selected: ${value?.displayName}",
                      //           );
                      //           setState(() {
                      //             _selectedRole = value;
                      //             _errorMessage = null;
                      //           });
                      //         },
                      //         activeColor: colorScheme.primary,
                      //         contentPadding: EdgeInsets.zero,
                      //       ),
                      //     ),
                      //   ],
                      // ),
                    ],
                  ),
                ),

                // Email Field
                MyTextField(
                  controller: _emailController,
                  hintText: "Email Address",
                  prefixIcon: Icons.email_rounded,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your email';
                    }
                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value)) {
                      return 'Please enter a valid email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Password Field
                MyTextField(
                  controller: _passwordController,
                  hintText: "Password",
                  prefixIcon: Icons.lock_rounded,
                  obscureText: _obscurePassword,
                  suffixIcon: _obscurePassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                  onSuffixIconTap: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    if (value.length < 6) {
                      return 'Password must be at least 6 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                // Confirm Password Field
                MyTextField(
                  controller: _confirmPasswordController,
                  hintText: "Confirm Password",
                  prefixIcon: Icons.lock_rounded,
                  obscureText: _obscureConfirmPassword,
                  suffixIcon: _obscureConfirmPassword
                      ? Icons.visibility_off
                      : Icons.visibility,
                  onSuffixIconTap: () {
                    setState(() {
                      _obscureConfirmPassword = !_obscureConfirmPassword;
                    });
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please confirm your password';
                    }
                    if (value != _passwordController.text) {
                      return 'Passwords do not match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                // Register Button
                MyButton(
                  text: "Register",
                  onTap: _register,
                  isLoading: _isLoading,
                  backgroundColor: colorScheme.primary,
                  textColor: Colors.white,
                ),
                const SizedBox(height: 24),
                // Divider
                Row(
                  children: [
                    Expanded(
                      child: Divider(
                        color: colorScheme.outline.withOpacity(0.3),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        "OR",
                        style: TextStyle(
                          color: colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Divider(
                        color: colorScheme.outline.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                // Login Button
                MyButton(
                  text: "Already have an account? Sign In",
                  onTap: widget.onLoginPressed,
                  isOutlined: true,
                  backgroundColor: colorScheme.primary,
                  textColor: colorScheme.primary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
