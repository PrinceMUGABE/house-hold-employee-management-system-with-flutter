import 'package:cloud_firestore/cloud_firestore.dart';

class HouseHelperProfile {
  final String uid;
  final String fullName;
  final String phoneNumber;
  final DateTime dateOfBirth;
  final String address;
  final String city;
  final String district;
  final List<String> services; // e.g., ['cleaning', 'cooking', 'childcare', 'gardening']
  final int experienceYears;
  final double hourlyRate;
  final String availability; // e.g., 'full-time', 'part-time', 'weekends'
  final String description;
  final List<String> languages;
  final bool hasReferences;
  final String? profileImageUrl;
  final bool isProfileComplete;
  final DateTime createdAt;
  final DateTime? updatedAt;

  HouseHelperProfile({
    required this.uid,
    required this.fullName,
    required this.phoneNumber,
    required this.dateOfBirth,
    required this.address,
    required this.city,
    required this.district,
    required this.services,
    required this.experienceYears,
    required this.hourlyRate,
    required this.availability,
    required this.description,
    required this.languages,
    required this.hasReferences,
    this.profileImageUrl,
    this.isProfileComplete = false,
    required this.createdAt,
    this.updatedAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullName': fullName,
      'phoneNumber': phoneNumber,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'address': address,
      'city': city,
      'district': district,
      'services': services,
      'experienceYears': experienceYears,
      'hourlyRate': hourlyRate,
      'availability': availability,
      'description': description,
      'languages': languages,
      'hasReferences': hasReferences,
      'profileImageUrl': profileImageUrl,
      'isProfileComplete': isProfileComplete,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
    };
  }

  // Create from Firestore document
  factory HouseHelperProfile.fromMap(Map<String, dynamic> map) {
    return HouseHelperProfile(
      uid: map['uid'] ?? '',
      fullName: map['fullName'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      dateOfBirth: (map['dateOfBirth'] as Timestamp).toDate(),
      address: map['address'] ?? '',
      city: map['city'] ?? '',
      district: map['district'] ?? '',
      services: List<String>.from(map['services'] ?? []),
      experienceYears: map['experienceYears'] ?? 0,
      hourlyRate: (map['hourlyRate'] ?? 0.0).toDouble(),
      availability: map['availability'] ?? '',
      description: map['description'] ?? '',
      languages: List<String>.from(map['languages'] ?? []),
      hasReferences: map['hasReferences'] ?? false,
      profileImageUrl: map['profileImageUrl'],
      isProfileComplete: map['isProfileComplete'] ?? false,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null 
          ? (map['updatedAt'] as Timestamp).toDate() 
          : null,
    );
  }

  // Copy with method for updates
  HouseHelperProfile copyWith({
    String? uid,
    String? fullName,
    String? phoneNumber,
    DateTime? dateOfBirth,
    String? address,
    String? city,
    String? district,
    List<String>? services,
    int? experienceYears,
    double? hourlyRate,
    String? availability,
    String? description,
    List<String>? languages,
    bool? hasReferences,
    String? profileImageUrl,
    bool? isProfileComplete,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HouseHelperProfile(
      uid: uid ?? this.uid,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      address: address ?? this.address,
      city: city ?? this.city,
      district: district ?? this.district,
      services: services ?? this.services,
      experienceYears: experienceYears ?? this.experienceYears,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      availability: availability ?? this.availability,
      description: description ?? this.description,
      languages: languages ?? this.languages,
      hasReferences: hasReferences ?? this.hasReferences,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

// Service for managing house helper profiles
class HouseHelperService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Collection reference
  CollectionReference get _houseHelpersCollection => 
      _firestore.collection('house_helpers');

  // Create or update house helper profile
  Future<void> createOrUpdateProfile(HouseHelperProfile profile) async {
    try {
      await _houseHelpersCollection.doc(profile.uid).set(
        profile.copyWith(
          updatedAt: DateTime.now(),
        ).toMap(),
        SetOptions(merge: true),
      );
    } catch (e) {
      throw Exception('Failed to save profile: $e');
    }
  }

  // Get house helper profile by UID
  Future<HouseHelperProfile?> getProfileByUid(String uid) async {
    try {
      final doc = await _houseHelpersCollection.doc(uid).get();
      if (doc.exists) {
        return HouseHelperProfile.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get profile: $e');
    }
  }

  // Check if profile exists and is complete
  Future<bool> isProfileComplete(String uid) async {
    try {
      final profile = await getProfileByUid(uid);
      return profile?.isProfileComplete ?? false;
    } catch (e) {
      return false;
    }
  }

  // Get all house helpers (for browsing)
  Future<List<HouseHelperProfile>> getAllProfiles({
    String? city,
    List<String>? services,
    double? maxHourlyRate,
  }) async {
    try {
      Query query = _houseHelpersCollection.where('isProfileComplete', isEqualTo: true);
      
      if (city != null) {
        query = query.where('city', isEqualTo: city);
      }
      
      if (maxHourlyRate != null) {
        query = query.where('hourlyRate', isLessThanOrEqualTo: maxHourlyRate);
      }
      
      final querySnapshot = await query.get();
      
      List<HouseHelperProfile> profiles = querySnapshot.docs
          .map((doc) => HouseHelperProfile.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
      
      // Filter by services if provided (Firestore doesn't support array-contains-any with other filters)
      if (services != null && services.isNotEmpty) {
        profiles = profiles.where((profile) {
          return services.any((service) => profile.services.contains(service));
        }).toList();
      }
      
      return profiles;
    } catch (e) {
      throw Exception('Failed to get profiles: $e');
    }
  }

  // Delete profile
  Future<void> deleteProfile(String uid) async {
    try {
      await _houseHelpersCollection.doc(uid).delete();
    } catch (e) {
      throw Exception('Failed to delete profile: $e');
    }
  }
}




