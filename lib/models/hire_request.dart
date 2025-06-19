import 'package:cloud_firestore/cloud_firestore.dart';

enum HireStatus {
  pending,
  ongoing,
  finished,
  canceled
}

class HireRequest {
  final String id;
  final String employerUid;
  final String helperUid;
  final String helperName;
  final String helperPhone;
  final DateTime startDate;
  final DateTime endDate;
  final int hoursPerDay;
  final String startTime; // Format: "HH:mm"
  final List<String> activities;
  final String workAddress;
  final double totalAmount;
  final double hourlyRate;
  final HireStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final DateTime? lastMessageAt;

  HireRequest({
    required this.id,
    required this.employerUid,
    required this.helperUid,
    required this.helperName,
    required this.helperPhone,
    required this.startDate,
    required this.endDate,
    required this.hoursPerDay,
    required this.startTime,
    required this.activities,
    required this.workAddress,
    required this.totalAmount,
    required this.hourlyRate,
    this.status = HireStatus.pending,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    this.lastMessageAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'employerUid': employerUid,
      'helperUid': helperUid,
      'helperName': helperName,
      'helperPhone': helperPhone,
      'startDate': Timestamp.fromDate(startDate),
      'endDate': Timestamp.fromDate(endDate),
      'hoursPerDay': hoursPerDay,
      'startTime': startTime,
      'activities': activities,
      'workAddress': workAddress,
      'totalAmount': totalAmount,
      'hourlyRate': hourlyRate,
      'status': status.name,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null ? Timestamp.fromDate(updatedAt!) : null,
      'lastMessageAt': lastMessageAt != null ? Timestamp.fromDate(lastMessageAt!) : null,
    };
  }

  // Create from Firestore document
  factory HireRequest.fromMap(Map<String, dynamic> map, String documentId) {
    return HireRequest(
      id: documentId,
      employerUid: map['employerUid'] ?? '',
      helperUid: map['helperUid'] ?? '',
      helperName: map['helperName'] ?? '',
      helperPhone: map['helperPhone'] ?? '',
      startDate: (map['startDate'] as Timestamp).toDate(),
      endDate: (map['endDate'] as Timestamp).toDate(),
      hoursPerDay: map['hoursPerDay'] ?? 0,
      startTime: map['startTime'] ?? '',
      activities: List<String>.from(map['activities'] ?? []),
      workAddress: map['workAddress'] ?? '',
      totalAmount: (map['totalAmount'] ?? 0.0).toDouble(),
      hourlyRate: (map['hourlyRate'] ?? 0.0).toDouble(),
      status: HireStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => HireStatus.pending,
      ),
      notes: map['notes'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      updatedAt: map['updatedAt'] != null 
          ? (map['updatedAt'] as Timestamp).toDate() 
          : null,
      lastMessageAt: map['lastMessageAt'] != null 
          ? (map['lastMessageAt'] as Timestamp).toDate() 
          : null,
    );
  }

  // Copy with method for updates
  HireRequest copyWith({
    String? id,
    String? employerUid,
    String? helperUid,
    String? helperName,
    String? helperPhone,
    DateTime? startDate,
    DateTime? endDate,
    int? hoursPerDay,
    String? startTime,
    List<String>? activities,
    String? workAddress,
    double? totalAmount,
    double? hourlyRate,
    HireStatus? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return HireRequest(
      id: id ?? this.id,
      employerUid: employerUid ?? this.employerUid,
      helperUid: helperUid ?? this.helperUid,
      helperName: helperName ?? this.helperName,
      helperPhone: helperPhone ?? this.helperPhone,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      hoursPerDay: hoursPerDay ?? this.hoursPerDay,
      startTime: startTime ?? this.startTime,
      activities: activities ?? this.activities,
      workAddress: workAddress ?? this.workAddress,
      totalAmount: totalAmount ?? this.totalAmount,
      hourlyRate: hourlyRate ?? this.hourlyRate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Calculate total days
  int get totalDays {
    return endDate.difference(startDate).inDays + 1;
  }

  // Calculate total hours
  int get totalHours {
    return totalDays * hoursPerDay;
  }

  // Get status display text
  String get statusDisplayText {
    switch (status) {
      case HireStatus.pending:
        return 'Pending';
      case HireStatus.ongoing:
        return 'On-going';
      case HireStatus.finished:
        return 'Finished';
      case HireStatus.canceled:
        return 'Canceled';
    }
  }

  // Get status color
  String get statusColor {
    switch (status) {
      case HireStatus.pending:
        return 'orange';
      case HireStatus.ongoing:
        return 'blue';
      case HireStatus.finished:
        return 'green';
      case HireStatus.canceled:
        return 'red';
    }
  }
}