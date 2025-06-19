import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:employement_management_app/models/house_helper_profile.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Modified sections of HouseHelperService class

class HouseHelperService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Collection reference
  CollectionReference get _houseHelpersCollection => 
      _firestore.collection('house_helpers');

  // Get all house helpers (for browsing) - MODIFIED
  Future<List<HouseHelperProfile>> getAllProfiles({
    String? city,
    List<String>? services,
    double? maxHourlyRate,
  }) async { 
    try {
      // Start with base query - only get complete profiles
      Query query = _houseHelpersCollection
          .where('isProfileComplete', isEqualTo: true);
      
      // Apply city filter if provided
      if (city != null && city != 'All Cities') {
        query = query.where('city', isEqualTo: city);
      }
      
      // Apply rate filter if provided
      if (maxHourlyRate != null) {
        query = query.where('hourlyRate', isLessThanOrEqualTo: maxHourlyRate);
      }
      
      // Execute query with proper error handling
      final querySnapshot = await query.get();
      
      if (querySnapshot.docs.isEmpty) {
        return [];
      }
      
      List<HouseHelperProfile> profiles = [];
      
      // Process each document safely
      for (var doc in querySnapshot.docs) {
        try {
          final data = doc.data();
          if (data != null && data is Map<String, dynamic>) {
            final profile = HouseHelperProfile.fromMap(data);
            profiles.add(profile);
          }
        } catch (docError) {
          // Log individual document errors but continue processing others
          print('Error processing document ${doc.id}: $docError');
          continue;
        }
      }
      
      // Filter by services if provided (Firestore doesn't support array-contains-any with other filters)
      if (services != null && services.isNotEmpty && !services.contains('All Services')) {
        profiles = profiles.where((profile) {
          return services.any((service) => profile.services.contains(service));
        }).toList();
      }
      
      return profiles;
    } catch (e) {
      // More specific error handling
      if (e.toString().contains('permission-denied') || e.toString().contains('insufficient permissions')) {
        throw Exception('Access denied. Please check Firestore security rules for the house_helpers collection.');
      } else if (e.toString().contains('unavailable')) {
        throw Exception('Firestore service is temporarily unavailable. Please try again.');
      } else {
        throw Exception('Failed to load house helpers: ${e.toString()}');
      }
    }
  }

  // Get house helper profile by UID - MODIFIED for better error handling
  Future<HouseHelperProfile?> getProfileByUid(String uid) async {
    try {
      final doc = await _houseHelpersCollection.doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return HouseHelperProfile.fromMap(doc.data() as Map<String, dynamic>);
      }
      return null;
    } catch (e) {
      if (e.toString().contains('permission-denied') || e.toString().contains('insufficient permissions')) {
        throw Exception('Access denied. Please check Firestore security rules.');
      }
      throw Exception('Failed to get profile: ${e.toString()}');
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

}