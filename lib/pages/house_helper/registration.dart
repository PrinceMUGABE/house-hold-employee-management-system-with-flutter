import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:employement_management_app/components/my_button.dart';
import 'package:employement_management_app/components/my_textfield.dart';
import 'package:employement_management_app/models/house_helper_profile.dart';
import './dashboard_page.dart';

class CompleteProfilePage extends StatefulWidget {
  final VoidCallback? onProfileCompleted;

  const CompleteProfilePage({super.key, this.onProfileCompleted});

  @override
  State<CompleteProfilePage> createState() => _CompleteProfilePageState();
}

class _CompleteProfilePageState extends State<CompleteProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final HouseHelperService _houseHelperService = HouseHelperService();
  
  // Form controllers
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _districtController = TextEditingController();
  final TextEditingController _experienceController = TextEditingController();
  final TextEditingController _hourlyRateController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  
  // Form state
  DateTime? _selectedDate;
  String? _selectedAvailability;
  List<String> _selectedServices = [];
  List<String> _selectedLanguages = [];
  bool _hasReferences = false;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Available options
  final List<String> _availableServices = [
    'Cleaning',
    'Cooking',
    'Childcare',
    'Elderly Care',
    'Gardening',
    'Laundry',
    'Shopping',
    'Pet Care',
  ];
  
  final List<String> _availableLanguages = [
    'English',
    'Kinyarwanda',
    'French',
    'Swahili',
  ];
  
  final List<String> _availabilityOptions = [
    'Full-time',
    'Part-time',
    'Weekends only',
    'Flexible',
  ];

  @override
  void dispose() {
    _fullNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _districtController.dispose();
    _experienceController.dispose();
    _hourlyRateController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 6570)), // 18 years ago
      firstDate: DateTime.now().subtract(const Duration(days: 25550)), // 70 years ago
      lastDate: DateTime.now().subtract(const Duration(days: 6570)), // 18 years ago
    );
    
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveProfile() async {
    // Reset error message
    setState(() {
      _errorMessage = null;
    });

    // Validate form
    if (!_formKey.currentState!.validate()) {
      setState(() {
        _errorMessage = "Please fix all form errors";
      });
      return;
    }
    
    // Validate required fields
    if (_selectedDate == null) {
      setState(() {
        _errorMessage = "Please select your date of birth";
      });
      return;
    }
    
    if (_selectedAvailability == null) {
      setState(() {
        _errorMessage = "Please select your availability";
      });
      return;
    }
    
    if (_selectedServices.isEmpty) {
      setState(() {
        _errorMessage = "Please select at least one service";
      });
      return;
    }
    
    if (_selectedLanguages.isEmpty) {
      setState(() {
        _errorMessage = "Please select at least one language";
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      debugPrint("Starting profile save process...");
      
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("User not authenticated. Please sign in again.");
      }

      debugPrint("Creating profile object for user: ${user.uid}");
      
      final profile = HouseHelperProfile(
        uid: user.uid,
        fullName: _fullNameController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        dateOfBirth: _selectedDate!,
        address: _addressController.text.trim(),
        city: _cityController.text.trim(),
        district: _districtController.text.trim(),
        services: _selectedServices,
        experienceYears: int.parse(_experienceController.text),
        hourlyRate: double.parse(_hourlyRateController.text),
        availability: _selectedAvailability!,
        description: _descriptionController.text.trim(),
        languages: _selectedLanguages,
        hasReferences: _hasReferences,
        isProfileComplete: true,
        createdAt: DateTime.now(),
      );

      debugPrint("Attempting to save profile to Firestore...");
      await _houseHelperService.createOrUpdateProfile(profile);
      debugPrint("Profile saved successfully!");

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile saved successfully!"))
      );

      // Trigger callback if provided
      if (widget.onProfileCompleted != null) {
        debugPrint("Executing onProfileCompleted callback");
        widget.onProfileCompleted!();
      }

      // Close the page after successful save
      if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HouseHelperDashboard()),
        (Route<dynamic> route) => false,
      );
    }
    } on FirebaseException catch (e) {
      debugPrint("Firebase error: ${e.code} - ${e.message}");
      setState(() {
        _errorMessage = "Failed to save profile: ${e.message}";
      });
    } on FormatException catch (e) {
      debugPrint("Format error: ${e.message}");
      setState(() {
        _errorMessage = "Invalid input format: ${e.message}";
      });
    } catch (e, stackTrace) {
      debugPrint("Unexpected error: $e");
      debugPrint("Stack trace: $stackTrace");
      setState(() {
        _errorMessage = "An unexpected error occurred: ${e.toString()}";
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Complete Your Profile"),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 48,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Let's complete your profile",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                        ),
                      ),
                      Text(
                        "This information will help households find you",
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurface.withOpacity(0.7),
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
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
                        Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(color: Colors.red.shade700, fontSize: 14),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // Personal Information Section
                _buildSectionTitle("Personal Information"),
                MyTextField(
                  controller: _fullNameController,
                  hintText: "Full Name",
                  prefixIcon: Icons.person,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your full name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                MyTextField(
                  controller: _phoneController,
                  hintText: "Phone Number",
                  prefixIcon: Icons.phone,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                // Date of Birth
                InkWell(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, color: Colors.grey.shade600),
                        const SizedBox(width: 12),
                        Text(
                          _selectedDate == null
                              ? "Date of Birth"
                              : "${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}",
                          style: TextStyle(
                            fontSize: 16,
                            color: _selectedDate == null
                                ? Colors.grey.shade600
                                : Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                // Location Information
                _buildSectionTitle("Location"),
                MyTextField(
                  controller: _addressController,
                  hintText: "Address",
                  prefixIcon: Icons.location_on,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: MyTextField(
                        controller: _cityController,
                        hintText: "City",
                        prefixIcon: Icons.location_city,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your city';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: MyTextField(
                        controller: _districtController,
                        hintText: "District",
                        prefixIcon: Icons.map,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your district';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Services Section
                _buildSectionTitle("Services Offered"),
                _buildServiceSelection(),
                const SizedBox(height: 24),
                
                // Experience and Rate
                _buildSectionTitle("Experience & Rate"),
                Row(
                  children: [
                    Expanded(
                      child: MyTextField(
                        controller: _experienceController,
                        hintText: "Years of Experience",
                        prefixIcon: Icons.work,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your experience';
                          }
                          if (int.tryParse(value) == null) {
                            return 'Please enter a valid number';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: MyTextField(
                        controller: _hourlyRateController,
                        hintText: "Hourly Rate (RWF)",
                        prefixIcon: Icons.attach_money,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your rate';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Please enter a valid amount';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                
                // Availability
                _buildSectionTitle("Availability"),
                _buildAvailabilitySelection(),
                const SizedBox(height: 24),
                
                // Languages
                _buildSectionTitle("Languages"),
                _buildLanguageSelection(),
                const SizedBox(height: 24),
                
                // Description
                _buildSectionTitle("About You"),
                MyTextField(
                  controller: _descriptionController,
                  hintText: "Tell us about yourself and your experience...",
                  prefixIcon: Icons.description,
                  maxLines: 4,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please provide a description';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                
                // References
                _buildSectionTitle("References"),
                CheckboxListTile(
                  title: const Text("I have references available"),
                  value: _hasReferences,
                  onChanged: (bool? value) {
                    setState(() {
                      _hasReferences = value ?? false;
                    });
                  },
                  activeColor: colorScheme.primary,
                ),
                const SizedBox(height: 32),
                
                // Save Button
                MyButton(
                  text: "Complete Profile",
                  onTap: _saveProfile,
                  isLoading: _isLoading,
                  backgroundColor: colorScheme.primary,
                  textColor: Colors.white,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  Widget _buildServiceSelection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _availableServices.map((service) {
        final isSelected = _selectedServices.contains(service);
        return FilterChip(
          label: Text(service),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedServices.add(service);
              } else {
                _selectedServices.remove(service);
              }
            });
          },
          selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
          checkmarkColor: Theme.of(context).colorScheme.primary,
        );
      }).toList(),
    );
  }

  Widget _buildAvailabilitySelection() {
    return Column(
      children: _availabilityOptions.map((option) {
        return RadioListTile<String>(
          title: Text(option),
          value: option,
          groupValue: _selectedAvailability,
          onChanged: (String? value) {
            setState(() {
              _selectedAvailability = value;
            });
          },
          activeColor: Theme.of(context).colorScheme.primary,
        );
      }).toList(),
    );
  }

  Widget _buildLanguageSelection() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _availableLanguages.map((language) {
        final isSelected = _selectedLanguages.contains(language);
        return FilterChip(
          label: Text(language),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              if (selected) {
                _selectedLanguages.add(language);
              } else {
                _selectedLanguages.remove(language);
              }
            });
          },
          selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
          checkmarkColor: Theme.of(context).colorScheme.primary,
        );
      }).toList(),
    );
  }
}