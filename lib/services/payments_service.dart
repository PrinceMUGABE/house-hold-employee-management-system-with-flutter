// services/payment_service.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/payments.dart';
import 'package:rxdart/rxdart.dart';

class PaymentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get _paymentsCollection =>
      _firestore.collection('payments');

  // Create new payment
  Future<String> createPayment(Payment payment) async {
    try {
      final docRef = await _paymentsCollection.add(payment.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create payment: $e');
    }
  }

  // Get payment by ID
  Future<Payment?> getPaymentById(String paymentId) async {
    try {
      final doc = await _paymentsCollection.doc(paymentId).get();
      if (doc.exists) {
        return Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get payment: $e');
    }
  }

  // Get payments by hire request ID
  Future<List<Payment>> getPaymentsByHireRequest(String hireRequestId) async {
    try {
      final querySnapshot = await _paymentsCollection
          .where('hireRequestId', isEqualTo: hireRequestId)
          .get();

      final payments = querySnapshot.docs
          .map(
            (doc) =>
                Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      payments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
      return payments;
    } catch (e) {
      throw Exception('Failed to get payments: $e');
    }
  }

  // Get all payments for a user (as employer or helper)
  Future<List<Payment>> getAllPaymentsForUser(String userId) async {
    try {
      final querySnapshot = await _paymentsCollection
          .where('employerUid', isEqualTo: userId)
          .get();

      final helperQuerySnapshot = await _paymentsCollection
          .where('helperUid', isEqualTo: userId)
          .get();

      final payments = <Payment>[];

      // Add payments where user is employer
      payments.addAll(
        querySnapshot.docs.map(
          (doc) => Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id),
        ),
      );

      // Add payments where user is helper
      payments.addAll(
        helperQuerySnapshot.docs.map(
          (doc) => Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id),
        ),
      );

      // Remove duplicates and sort
      final uniquePayments = payments.toSet().toList();
      uniquePayments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

      return uniquePayments;
    } catch (e) {
      throw Exception('Failed to get user payments: $e');
    }
  }

  // Stream all payments for a user (real-time updates) - IMPROVED VERSION
  Stream<List<Payment>> streamAllPaymentsForUser(String userId) {
    // Create streams for both employer and helper payments
    final employerStream = _paymentsCollection
        .where('employerUid', isEqualTo: userId)
        .snapshots();

    final helperStream = _paymentsCollection
        .where('helperUid', isEqualTo: userId)
        .snapshots();

    // Use CombineLatest2 to combine both streams
    return Rx.combineLatest2<QuerySnapshot, QuerySnapshot, List<Payment>>(
      employerStream,
      helperStream,
      (employerSnapshot, helperSnapshot) {
        final payments = <Payment>[];

        // Add employer payments
        payments.addAll(
          employerSnapshot.docs.map(
            (doc) =>
                Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          ),
        );

        // Add helper payments
        payments.addAll(
          helperSnapshot.docs.map(
            (doc) =>
                Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          ),
        );

        // Remove duplicates and sort
        final uniquePayments = payments.toSet().toList();
        uniquePayments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

        return uniquePayments;
      },
    );
  }

  // Update payment status
  Future<void> updatePaymentStatus(
    String paymentId,
    PaymentStatus status,
  ) async {
    try {
      await _paymentsCollection.doc(paymentId).update({'status': status.name});
    } catch (e) {
      throw Exception('Failed to update payment status: $e');
    }
  }

  // Stream payments for a hire request (real-time updates)
  Stream<List<Payment>> streamPaymentsByHireRequest(String hireRequestId) {
    return _paymentsCollection
        .where('hireRequestId', isEqualTo: hireRequestId)
        .snapshots()
        .map((snapshot) {
          final payments = snapshot.docs
              .map(
                (doc) =>
                    Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id),
              )
              .toList();

          payments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
          return payments;
        });
  }

  // Delete payment
  Future<void> deletePayment(String paymentId) async {
    try {
      await _paymentsCollection.doc(paymentId).delete();
    } catch (e) {
      throw Exception('Failed to delete payment: $e');
    }
  }

  // Get all payments for logged-in user as employer (house holder)
  Future<List<Payment>> getPaymentsForEmployer(String employerUid) async {
    try {
      final querySnapshot = await _paymentsCollection
          .where('employerUid', isEqualTo: employerUid)
          .get();

      final payments = querySnapshot.docs
          .map(
            (doc) =>
                Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      payments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
      return payments;
    } catch (e) {
      throw Exception('Failed to get employer payments: $e');
    }
  }

  // Get all payments for logged-in user as helper
  Future<List<Payment>> getPaymentsForHelper(String helperUid) async {
    try {
      final querySnapshot = await _paymentsCollection
          .where('helperUid', isEqualTo: helperUid)
          .get();

      final payments = querySnapshot.docs
          .map(
            (doc) =>
                Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          )
          .toList();

      payments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));
      return payments;
    } catch (e) {
      throw Exception('Failed to get helper payments: $e');
    }
  }

  // Combined stream for all payments (both as employer and helper) - FIXED VERSION
  Stream<List<Payment>> streamAllUserPayments(String userId) {
    // Create query for payments where user is employer
    final employerQuery = _paymentsCollection.where(
      'employerUid',
      isEqualTo: userId,
    );

    // Create query for payments where user is helper
    final helperQuery = _paymentsCollection.where(
      'helperUid',
      isEqualTo: userId,
    );

    // Use CombineLatest2 instead of StreamZip
    return Rx.combineLatest2<QuerySnapshot, QuerySnapshot, List<Payment>>(
      employerQuery.snapshots(),
      helperQuery.snapshots(),
      (employerSnapshot, helperSnapshot) {
        final allPayments = <Payment>[];

        // Add employer payments
        allPayments.addAll(
          employerSnapshot.docs.map(
            (doc) => Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          ),
        );

        // Add helper payments
        allPayments.addAll(
          helperSnapshot.docs.map(
            (doc) => Payment.fromMap(doc.data() as Map<String, dynamic>, doc.id),
          ),
        );

        // Remove duplicates and sort by date (newest first)
        final uniquePayments = allPayments.toSet().toList();
        uniquePayments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

        return uniquePayments;
      },
    );
  }


}