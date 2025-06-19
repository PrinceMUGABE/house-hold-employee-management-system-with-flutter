// models/payment.dart
import 'package:cloud_firestore/cloud_firestore.dart';

enum PaymentStatus {
  pending,
  completed,
  failed,
  refunded
}

class Payment {
  final String id;
  final String hireRequestId;
  final double amount;
  final PaymentStatus status;
  final DateTime paymentDate;
  final String? transactionId;
  final String? paymentMethod;
  final String? notes;
  final DateTime createdAt;

  Payment({
    required this.id,
    required this.hireRequestId,
    required this.amount,
    this.status = PaymentStatus.pending,
    required this.paymentDate,
    this.transactionId,
    this.paymentMethod,
    this.notes,
    required this.createdAt,
  });

  // Convert to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'hireRequestId': hireRequestId,
      'amount': amount,
      'status': status.name,
      'paymentDate': Timestamp.fromDate(paymentDate),
      'transactionId': transactionId,
      'paymentMethod': paymentMethod,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // Create from Firestore document
  factory Payment.fromMap(Map<String, dynamic> map, String documentId) {
    return Payment(
      id: documentId,
      hireRequestId: map['hireRequestId'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      status: PaymentStatus.values.firstWhere(
        (e) => e.name == map['status'],
        orElse: () => PaymentStatus.pending,
      ),
      paymentDate: (map['paymentDate'] as Timestamp).toDate(),
      transactionId: map['transactionId'],
      paymentMethod: map['paymentMethod'],
      notes: map['notes'],
      createdAt: (map['createdAt'] as Timestamp).toDate(),
    );
  }

  // Get status display text
  String get statusDisplayText {
    switch (status) {
      case PaymentStatus.pending:
        return 'Pending';
      case PaymentStatus.completed:
        return 'Completed';
      case PaymentStatus.failed:
        return 'Failed';
      case PaymentStatus.refunded:
        return 'Refunded';
    }
  }

  // Get status color
  String get statusColor {
    switch (status) {
      case PaymentStatus.pending:
        return 'orange';
      case PaymentStatus.completed:
        return 'green';
      case PaymentStatus.failed:
        return 'red';
      case PaymentStatus.refunded:
        return 'blue';
    }
  }
}