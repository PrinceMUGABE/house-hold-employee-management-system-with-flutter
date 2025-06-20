import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/hire_request.dart';
import 'package:flutter/foundation.dart';

class HireRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _hireRequestsCollection =>
      _firestore.collection('hire_requests');

  // Create new hire request
  Future<String> createHireRequest(HireRequest request) async {
    try {
      final docRef = await _hireRequestsCollection.add(request.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create hire request: $e');
    }
  }

  // Get hire request by ID
  Future<HireRequest?> getHireRequestById(String requestId) async {
    try {
      final doc = await _hireRequestsCollection.doc(requestId).get();
      if (doc.exists) {
        return HireRequest.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get hire request: $e');
    }
  }

  // Get hire requests by employer UID - FIXED VERSION
  Future<List<HireRequest>> getHireRequestsByEmployer(
    String employerUid,
  ) async {
    try {
      final querySnapshot = await _hireRequestsCollection
          .where('employerUid', isEqualTo: employerUid)
          .get(); // Removed orderBy temporarily

      // Convert to list and sort in memory
      List<HireRequest> hireRequests = querySnapshot.docs
          .map(
            (doc) =>
                HireRequest.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      // Sort by createdAt in descending order (newest first)
      hireRequests.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return hireRequests;
    } catch (e) {
      throw Exception('Failed to get employer hire requests: $e');
    }
  }

  // Get hire requests by helper UID - FIXED VERSION
  Future<List<HireRequest>> getHireRequestsByHelper(String helperUid) async {
    try {
      final querySnapshot = await _hireRequestsCollection
          .where('helperUid', isEqualTo: helperUid)
          .get(); // Removed orderBy temporarily

      // Convert to list and sort in memory
      List<HireRequest> hireRequests = querySnapshot.docs
          .map(
            (doc) =>
                HireRequest.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      // Sort by createdAt in descending order (newest first)
      hireRequests.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return hireRequests;
    } catch (e) {
      throw Exception('Failed to get helper hire requests: $e');
    }
  }

  // Update hire request status
  Future<void> updateHireRequestStatus(
    String requestId,
    HireStatus status,
  ) async {
    try {
      await _hireRequestsCollection.doc(requestId).update({
        'status': status.name,
        'updatedAt': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      throw Exception('Failed to update hire request status: $e');
    }
  }

  // Update hire request
  Future<void> updateHireRequest(HireRequest request) async {
    try {
      await _hireRequestsCollection
          .doc(request.id)
          .update(request.copyWith(updatedAt: DateTime.now()).toMap());
    } catch (e) {
      throw Exception('Failed to update hire request: $e');
    }
  }

  // Delete hire request
  Future<void> deleteHireRequest(String requestId) async {
    try {
      await _hireRequestsCollection.doc(requestId).delete();
    } catch (e) {
      throw Exception('Failed to delete hire request: $e');
    }
  }

  // Get hire requests by status - FIXED VERSION
  Future<List<HireRequest>> getHireRequestsByStatus(
    String uid,
    HireStatus status, {
    bool isEmployer = true,
  }) async {
    try {
      final field = isEmployer ? 'employerUid' : 'helperUid';
      final querySnapshot = await _hireRequestsCollection
          .where(field, isEqualTo: uid)
          .where('status', isEqualTo: status.name)
          .get(); // Removed orderBy temporarily

      // Convert to list and sort in memory
      List<HireRequest> hireRequests = querySnapshot.docs
          .map(
            (doc) =>
                HireRequest.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      // Sort by createdAt in descending order (newest first)
      hireRequests.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return hireRequests;
    } catch (e) {
      throw Exception('Failed to get hire requests by status: $e');
    }
  }

  // Stream hire requests for real-time updates - FIXED VERSION
  Stream<List<HireRequest>> streamHireRequestsByEmployer(String employerUid) {
    return _hireRequestsCollection
        .where('employerUid', isEqualTo: employerUid)
        .snapshots()
        .map((snapshot) {
          List<HireRequest> hireRequests = snapshot.docs
              .map(
                (doc) => HireRequest.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList();

          // Sort by createdAt in descending order (newest first)
          hireRequests.sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return hireRequests;
        });
  }

  // Stream hire requests for helper - FIXED VERSION
  Stream<List<HireRequest>> streamHireRequestsByHelper(String helperUid) {
    return _hireRequestsCollection
        .where('helperUid', isEqualTo: helperUid)
        .snapshots()
        .map((snapshot) {
          List<HireRequest> hireRequests = snapshot.docs
              .map(
                (doc) => HireRequest.fromMap(
                  doc.data() as Map<String, dynamic>,
                  doc.id,
                ),
              )
              .toList();

          // Sort by createdAt in descending order (newest first)
          hireRequests.sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return hireRequests;
        });
  }

  // Get today's active hire requests for a helper
  Future<List<HireRequest>> getTodaysHireRequests(String helperUid) async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = DateTime(now.year, now.month, now.day, 23, 59, 59);

      if (kDebugMode) {
        print('Fetching today\'s hire requests for helper: $helperUid');
        print('Date range: $startOfDay to $endOfDay');
      }

      final querySnapshot = await _hireRequestsCollection
          .where('helperUid', isEqualTo: helperUid)
          .where('status', isEqualTo: HireStatus.ongoing.name)
          .where(
            'endDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
          )
          .where('startDate', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
          .orderBy('startDate')
          .get();

      if (kDebugMode) {
        print('Found ${querySnapshot.docs.length} requests for today');
      }

      return querySnapshot.docs
          .map(
            (doc) =>
                HireRequest.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error getting today\'s hire requests: $e');
      }
      throw Exception(
        'Failed to get today\'s hire requests. Please try again later.',
      );
    }
  }

  // Get upcoming hire requests for a helper
  Future<List<HireRequest>> getUpcomingHireRequests(String helperUid) async {
    try {
      final now = DateTime.now();
      final startOfTomorrow = DateTime(now.year, now.month, now.day + 1);

      if (kDebugMode) {
        print('Fetching upcoming hire requests for helper: $helperUid');
        print('Starting from: $startOfTomorrow');
      }

      final querySnapshot = await _hireRequestsCollection
          .where('helperUid', isEqualTo: helperUid)
          .where('status', isEqualTo: HireStatus.ongoing.name)
          .where(
            'startDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfTomorrow),
          )
          .orderBy('startDate')
          .get();

      if (kDebugMode) {
        print('Found ${querySnapshot.docs.length} upcoming requests');
      }

      return querySnapshot.docs
          .map(
            (doc) =>
                HireRequest.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();
    } catch (e) {
      if (kDebugMode) {
        print('Error getting upcoming hire requests: $e');
      }
      throw Exception(
        'Failed to get upcoming hire requests. Please try again later.',
      );
    }
  }

  Future<Map<DateTime, List<HireRequest>>> getHireRequestsGroupedByDate(
    String helperUid,
  ) async {
    try {
      final now = DateTime.now();
      final startOfToday = DateTime(now.year, now.month, now.day);

      if (kDebugMode) {
        print('Fetching grouped hire requests for helper: $helperUid');
        print('Starting from: $startOfToday');
      }

      final querySnapshot = await _hireRequestsCollection
          .where('helperUid', isEqualTo: helperUid)
          .where(
            'status',
            whereIn: [HireStatus.ongoing.name, HireStatus.pending.name],
          )
          .where(
            'endDate',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfToday),
          )
          .orderBy('endDate')
          .get();

      if (kDebugMode) {
        print('Found ${querySnapshot.docs.length} relevant requests');
      }

      final allRequests = querySnapshot.docs
          .map(
            (doc) =>
                HireRequest.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      // Group by date
      final Map<DateTime, List<HireRequest>> groupedRequests = {};
      for (final request in allRequests) {
        // For multi-day requests, include them in each day they span
        final days = request.endDate.difference(request.startDate).inDays + 1;

        for (int i = 0; i < days; i++) {
          final date = DateTime(
            request.startDate.year,
            request.startDate.month,
            request.startDate.day + i,
          );

          groupedRequests.putIfAbsent(date, () => []).add(request);
        }
      }

      // Sort the map by date
      final sortedKeys = groupedRequests.keys.toList()..sort();
      return Map.fromEntries(
        sortedKeys.map((key) => MapEntry(key, groupedRequests[key]!)),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error getting grouped hire requests: $e');
      }
      throw Exception(
        'Failed to load scheduled activities. Please check your internet connection and try again.',
      );
    }
  }

  Stream<QuerySnapshot> getAllHireRequestsStream() {
    return _hireRequestsCollection
        .orderBy('createdAt', descending: true)
        .snapshots();
  }
}
