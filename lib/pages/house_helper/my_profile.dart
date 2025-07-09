import 'package:flutter/material.dart';
import 'package:employement_management_app/models/house_helper_profile.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../services/image_service.dart';

class HouseHelperProfilePage extends StatefulWidget {
  const HouseHelperProfilePage({super.key});

  @override
  State<HouseHelperProfilePage> createState() => _HouseHelperProfilePageState();
}

class _HouseHelperProfilePageState extends State<HouseHelperProfilePage> {
  final HouseHelperService _profileService = HouseHelperService();
  final _formKey = GlobalKey<FormState>();
  late HouseHelperProfile _profile;
  bool _isLoading = true;
  bool _isEditing = false;
  File? _profileImage;
  final ImagePicker _picker = ImagePicker();
  final List<String> _availableServices = [
    'Cleaning',
    'Cooking',
    'Childcare',
    'Elderly Care',
    'Gardening',
    'Laundry',
    'Ironing',
    'Pet Care',
    'Driving',
  ];
  final List<String> _availableLanguages = [
    'English',
    'Hindi',
    'Tamil',
    'Telugu',
    'Malayalam',
    'Kannada',
    'Bengali',
    'Marathi',
    'Gujarati',
    'Other',
  ];
  final List<String> _availabilityOptions = [
    'Full-time',
    'Part-time',
    'Weekends only',
    'Flexible',
    'On-call',
  ];

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final profile = await _profileService.getProfileByUid(user.uid);
        if (profile != null) {
          setState(() {
            _profile = profile;
            _isLoading = false;
          });
        } else {
          // Create a new profile if one doesn't exist
          setState(() {
            _profile = HouseHelperProfile(
              uid: user.uid,
              fullName: '',
              phoneNumber: '',
              dateOfBirth: DateTime.now().subtract(
                const Duration(days: 365 * 20),
              ),
              address: '',
              city: '',
              district: '',
              services: [],
              experienceYears: 0,
              hourlyRate: 0.0,
              availability: 'Full-time',
              description: '',
              languages: [],
              hasReferences: false,
              isProfileComplete: false,
              createdAt: DateTime.now(),
            );
            _isLoading = false;
            _isEditing =
                true; // Automatically go into edit mode for new profiles
          });
        }
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to load profile: $e')));
    }
  }

  Future<void> _pickImage() async {
  try {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _isLoading = true);

      // Delete old image if exists
      if (_profile.profileImageUrl != null) {
        await ImageService().deleteOldImage(_profile.profileImageUrl);
      }

      // Upload new image
      final imageUrl = await ImageService().uploadImage(
        File(pickedFile.path),
        FirebaseAuth.instance.currentUser!.uid,
      );

      setState(() {
        _profileImage = File(pickedFile.path);
        _profile = _profile.copyWith(profileImageUrl: imageUrl);
      });
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to update image: ${e.toString()}')),
    );
  } finally {
    setState(() => _isLoading = false);
  }
}
  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      setState(() {
        _isLoading = true;
      });

      try {
        // Include profileImageUrl in the saved profile
        final updatedProfile = _profile.copyWith(
          isProfileComplete: true,
          updatedAt: DateTime.now(),
          profileImageUrl: _profile.profileImageUrl, // Ensure this is included
        );

        await _profileService.createOrUpdateProfile(updatedProfile);

        setState(() {
          _isEditing = false;
          _profile = updatedProfile;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully')),
        );
      } catch (e) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Failed to save profile: $e')));
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // Replace the _buildViewMode() method with this improved version
  Widget _buildViewMode() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Profile Header Card
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.blue.shade50, Colors.blue.shade100],
                ),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: CircleAvatar(
                          radius: 60,
                          backgroundColor: Colors.grey.shade300,
                          backgroundImage: _profile.profileImageUrl != null
                              ? NetworkImage(_profile.profileImageUrl!)
                              : const AssetImage('assets/images/default_profile.png')
                                    as ImageProvider,
                          child: _profile.profileImageUrl == null
                              ? Icon(
                                  Icons.person,
                                  size: 60,
                                  color: Colors.grey.shade600,
                                )
                              : null,
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.blue,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.white,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _isEditing = true;
                              });
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _profile.fullName.isEmpty
                        ? 'Add Your Name'
                        : _profile.fullName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade100,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.green.shade300),
                    ),
                    child: Text(
                      _profile.availability,
                      style: TextStyle(
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // Contact Information Card
          _buildInfoCard('Contact Information', Icons.contact_phone, [
            _buildProfileItem(
              'Phone Number',
              _profile.phoneNumber.isEmpty
                  ? 'Not provided'
                  : _profile.phoneNumber,
              Icons.phone,
            ),
            _buildProfileItem(
              'Address',
              _profile.address.isEmpty ? 'Not provided' : _profile.address,
              Icons.home,
            ),
            _buildProfileItem(
              'City',
              _profile.city.isEmpty ? 'Not provided' : _profile.city,
              Icons.location_city,
            ),
            _buildProfileItem(
              'District',
              _profile.district.isEmpty ? 'Not provided' : _profile.district,
              Icons.map,
            ),
          ]),

          const SizedBox(height: 16),

          // Professional Information Card
          _buildInfoCard('Professional Information', Icons.work, [
            _buildProfileItem(
              'Services Offered',
              _profile.services.isEmpty
                  ? 'None specified'
                  : _profile.services.join(', '),
              Icons.cleaning_services,
            ),
            _buildProfileItem(
              'Experience',
              '${_profile.experienceYears} years',
              Icons.timeline,
            ),
            _buildProfileItem(
              'Hourly Rate',
              'FRW${_profile.hourlyRate.toStringAsFixed(2)}',
              Icons.attach_money,
            ),
            _buildProfileItem(
              'Languages',
              _profile.languages.isEmpty
                  ? 'None specified'
                  : _profile.languages.join(', '),
              Icons.language,
            ),
            _buildProfileItem(
              'References Available',
              _profile.hasReferences ? 'Yes' : 'No',
              Icons.verified_user,
            ),
          ]),

          const SizedBox(height: 16),

          // Personal Information Card
          _buildInfoCard('Personal Information', Icons.person, [
            _buildProfileItem(
              'Date of Birth',
              '${_profile.dateOfBirth.day}/${_profile.dateOfBirth.month}/${_profile.dateOfBirth.year}',
              Icons.cake,
            ),
          ]),

          if (_profile.description.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildInfoCard('About Me', Icons.info, [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  _profile.description,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.5,
                    color: Colors.black87,
                  ),
                ),
              ),
            ]),
          ],

          const SizedBox(height: 24),

          // Edit Profile Button
          Container(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
              icon: const Icon(Icons.edit, color: Colors.white),
              label: const Text(
                'Edit Profile',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Add this helper method for info cards
  Widget _buildInfoCard(String title, IconData icon, List<Widget> children) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.blue, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  // Replace the existing _buildProfileItem method with this enhanced version
  Widget _buildProfileItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.grey.shade600),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditMode() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            GestureDetector(
              onTap: _pickImage,
              child: CircleAvatar(
                radius: 60,
                backgroundImage: _profileImage != null
                    ? FileImage(_profileImage!)
                    : _profile.profileImageUrl != null
                    ? NetworkImage(_profile.profileImageUrl!)
                    : const AssetImage('assets/images/default_profile.png')
                          as ImageProvider,
                child: Stack(
                  children: [
                    if (_profileImage == null &&
                        _profile.profileImageUrl == null)
                      const Center(
                        child: Icon(
                          Icons.add_a_photo,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                    const Align(
                      alignment: Alignment.bottomRight,
                      child: Icon(Icons.edit, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              initialValue: _profile.fullName,
              decoration: const InputDecoration(
                labelText: 'Full Name',
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your full name';
                }
                return null;
              },
              onSaved: (value) {
                _profile = _profile.copyWith(fullName: value);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _profile.phoneNumber,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone),
              ),
              keyboardType: TextInputType.phone,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your phone number';
                }
                if (!RegExp(r'^[0-9]{10}$').hasMatch(value)) {
                  return 'Please enter a valid 10-digit phone number';
                }
                return null;
              },
              onSaved: (value) {
                _profile = _profile.copyWith(phoneNumber: value);
              },
            ),
            const SizedBox(height: 16),
            GestureDetector(
              onTap: () => _selectDate(context),
              child: AbsorbPointer(
                child: TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Date of Birth',
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  controller: TextEditingController(
                    text:
                        '${_profile.dateOfBirth.day}/${_profile.dateOfBirth.month}/${_profile.dateOfBirth.year}',
                  ),
                  validator: (value) {
                    if (_profile.dateOfBirth == null) {
                      return 'Please select your date of birth';
                    }
                    return null;
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _profile.address,
              decoration: const InputDecoration(
                labelText: 'Address',
                prefixIcon: Icon(Icons.home),
              ),
              maxLines: 2,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your address';
                }
                return null;
              },
              onSaved: (value) {
                _profile = _profile.copyWith(address: value);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _profile.city,
              decoration: const InputDecoration(
                labelText: 'City',
                prefixIcon: Icon(Icons.location_city),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your city';
                }
                return null;
              },
              onSaved: (value) {
                _profile = _profile.copyWith(city: value);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _profile.district,
              decoration: const InputDecoration(
                labelText: 'District',
                prefixIcon: Icon(Icons.map),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your district';
                }
                return null;
              },
              onSaved: (value) {
                _profile = _profile.copyWith(district: value);
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _profile.availability,
              decoration: const InputDecoration(
                labelText: 'Availability',
                prefixIcon: Icon(Icons.schedule),
              ),
              items: _availabilityOptions.map((option) {
                return DropdownMenuItem(value: option, child: Text(option));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _profile = _profile.copyWith(availability: value);
                });
              },
            ),
            const SizedBox(height: 16),
            MultiSelectChipField(
              title: 'Services Offered',
              items: _availableServices,
              selectedItems: _profile.services,
              onSelectionChanged: (selected) {
                _profile = _profile.copyWith(services: selected);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _profile.experienceYears.toString(),
              decoration: const InputDecoration(
                labelText: 'Years of Experience',
                prefixIcon: Icon(Icons.work),
              ),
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
              onSaved: (value) {
                _profile = _profile.copyWith(
                  experienceYears: int.tryParse(value ?? '0') ?? 0,
                );
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _profile.hourlyRate.toString(),
              decoration: const InputDecoration(
                labelText: 'Hourly Rate (FRW)',
                prefixIcon: Icon(Icons.attach_money),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your hourly rate';
                }
                if (double.tryParse(value) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
              onSaved: (value) {
                _profile = _profile.copyWith(
                  hourlyRate: double.tryParse(value ?? '0') ?? 0.0,
                );
              },
            ),
            const SizedBox(height: 16),
            MultiSelectChipField(
              title: 'Languages Spoken',
              items: _availableLanguages,
              selectedItems: _profile.languages,
              onSelectionChanged: (selected) {
                _profile = _profile.copyWith(languages: selected);
              },
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Has References'),
              value: _profile.hasReferences,
              onChanged: (value) {
                setState(() {
                  _profile = _profile.copyWith(hasReferences: value);
                });
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              initialValue: _profile.description,
              decoration: const InputDecoration(
                labelText: 'About Me',
                prefixIcon: Icon(Icons.info),
                hintText: 'Tell potential employers about yourself...',
              ),
              maxLines: 4,
              onSaved: (value) {
                _profile = _profile.copyWith(description: value ?? '');
              },
            ),
            // Replace the buttons section in _buildEditMode() method with this:
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 50,
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _isEditing = false;
                        });
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade700,
                        side: BorderSide(
                          color: Colors.grey.shade400,
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        elevation: 3,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Save Profile',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _profile.dateOfBirth,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _profile.dateOfBirth) {
      setState(() {
        _profile = _profile.copyWith(dateOfBirth: picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        actions: [
          if (!_isEditing && !_isLoading)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                setState(() {
                  _isEditing = true;
                });
              },
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _isEditing
          ? _buildEditMode()
          : _buildViewMode(),
    );
  }
}

class MultiSelectChipField extends StatefulWidget {
  final String title;
  final List<String> items;
  final List<String> selectedItems;
  final Function(List<String>) onSelectionChanged;

  const MultiSelectChipField({
    super.key,
    required this.title,
    required this.items,
    required this.selectedItems,
    required this.onSelectionChanged,
  });

  @override
  State<MultiSelectChipField> createState() => _MultiSelectChipFieldState();
}

class _MultiSelectChipFieldState extends State<MultiSelectChipField> {
  late List<String> _selectedItems;

  @override
  void initState() {
    super.initState();
    _selectedItems = List.from(widget.selectedItems);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(widget.title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8.0,
          runSpacing: 4.0,
          children: widget.items.map((item) {
            return FilterChip(
              label: Text(item),
              selected: _selectedItems.contains(item),
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedItems.add(item);
                  } else {
                    _selectedItems.remove(item);
                  }
                  widget.onSelectionChanged(_selectedItems);
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
