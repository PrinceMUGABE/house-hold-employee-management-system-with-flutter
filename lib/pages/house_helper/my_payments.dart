// screens/payment_details_page.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/hire_request.dart';
import '../../models/payments.dart';
import '../../services/payments_service.dart';
import '../../services/paypack_service.dart';

enum PaymentMethod { mtn, airtel }

class PaymentDetailsPage extends StatefulWidget {
  final HireRequest hireRequest;
  final bool isHouseHelper; // Added to determine if user is a house helper

  const PaymentDetailsPage({
    super.key, 
    required this.hireRequest,
    required this.isHouseHelper, // Required parameter
  });

  @override
  State<PaymentDetailsPage> createState() => _PaymentDetailsPageState();
}

class _PaymentDetailsPageState extends State<PaymentDetailsPage> {
  final PaymentService _paymentService = PaymentService();
  final PayPackService _payPackService = PayPackService();
  late Stream<List<Payment>> _paymentsStream;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _paymentsStream = _paymentService.streamPaymentsByHireRequest(
      widget.hireRequest.id,
    );
  }

  void _showAddPaymentDialog() {
    final _formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    final phoneController = TextEditingController();
    
    PaymentMethod? selectedPaymentMethod;
    bool isProcessing = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Add New Payment'),
            content: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Payment Method Selection
                    const Text(
                      'Select Payment Method',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),

                    // Enhanced Radio Button Layout
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                setDialogState(() {
                                  selectedPaymentMethod = PaymentMethod.mtn;
                                  phoneController.clear();
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      selectedPaymentMethod == PaymentMethod.mtn
                                      ? Colors.blue.withOpacity(0.1)
                                      : Colors.transparent,
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(8),
                                    bottomLeft: Radius.circular(8),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Radio<PaymentMethod>(
                                      value: PaymentMethod.mtn,
                                      groupValue: selectedPaymentMethod,
                                      onChanged: (value) {
                                        setDialogState(() {
                                          selectedPaymentMethod = value;
                                          phoneController.clear();
                                        });
                                      },
                                    ),
                                    const Text(
                                      'MTN',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 50,
                            color: Colors.grey.shade300,
                          ),
                          Expanded(
                            child: InkWell(
                              onTap: () {
                                setDialogState(() {
                                  selectedPaymentMethod = PaymentMethod.airtel;
                                  phoneController.clear();
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      selectedPaymentMethod ==
                                          PaymentMethod.airtel
                                      ? Colors.red.withOpacity(0.1)
                                      : Colors.transparent,
                                  borderRadius: const BorderRadius.only(
                                    topRight: Radius.circular(8),
                                    bottomRight: Radius.circular(8),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Radio<PaymentMethod>(
                                      value: PaymentMethod.airtel,
                                      groupValue: selectedPaymentMethod,
                                      onChanged: (value) {
                                        setDialogState(() {
                                          selectedPaymentMethod = value;
                                          phoneController.clear();
                                        });
                                      },
                                    ),
                                    const Text(
                                      'Airtel',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Phone Number Input
                    TextFormField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Phone Number',
                        hintText: selectedPaymentMethod == PaymentMethod.mtn
                            ? '078xxxxxxx or 079xxxxxxx'
                            : selectedPaymentMethod == PaymentMethod.airtel
                            ? '072xxxxxxx or 073xxxxxxx'
                            : 'Select payment method first',
                        prefixIcon: const Icon(Icons.phone),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      validator: (value) {
                        if (selectedPaymentMethod == null) {
                          return 'Please select a payment method';
                        }
                        if (value == null || value.isEmpty) {
                          return 'Please enter phone number';
                        }
                        if (value.length != 10) {
                          return 'Phone number must be 10 digits';
                        }
                        if (selectedPaymentMethod == PaymentMethod.mtn) {
                          if (!value.startsWith('078') &&
                              !value.startsWith('079')) {
                            return 'MTN numbers must start with 078 or 079';
                          }
                        } else if (selectedPaymentMethod ==
                            PaymentMethod.airtel) {
                          if (!value.startsWith('072') &&
                              !value.startsWith('073')) {
                            return 'Airtel numbers must start with 072 or 073';
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Amount Input
                    StreamBuilder<List<Payment>>(
                      stream: _paymentsStream,
                      builder: (context, snapshot) {
                        double balance = widget.hireRequest.totalAmount;
                        if (snapshot.hasData) {
                          final paidAmount = snapshot.data!
                              .where((p) => p.status == PaymentStatus.completed)
                              .fold(0.0, (sum, p) => sum + p.amount);
                          balance = widget.hireRequest.totalAmount - paidAmount;
                        }

                        return Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: balance > 0
                                    ? Colors.red.withOpacity(0.1)
                                    : Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: balance > 0
                                      ? Colors.red
                                      : Colors.green,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                'Available Balance: ${balance.toStringAsFixed(0)} FRW',
                                style: TextStyle(
                                  color: balance > 0
                                      ? Colors.red
                                      : Colors.green,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: amountController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: 'Amount',
                                suffixText: 'FRW',
                                prefixIcon: const Icon(Icons.money),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Please enter amount';
                                }
                                final amount = double.tryParse(value);
                                if (amount == null) {
                                  return 'Invalid amount';
                                }
                                if (amount < 100) {
                                  return 'Minimum amount is 100 FRW';
                                }
                                if (amount > balance) {
                                  return 'Amount cannot exceed balance (${balance.toStringAsFixed(0)} FRW)';
                                }
                                return null;
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: isProcessing ? null : () => Navigator.pop(context),
                style: TextButton.styleFrom(foregroundColor: Colors.grey[600]),
                child: const Text(
                  'Cancel',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ),
              ElevatedButton(
                onPressed: isProcessing
                    ? null
                    : () async {
                        if (_formKey.currentState!.validate()) {
                          setDialogState(() => isProcessing = true);

                          try {
                            final amount = double.parse(amountController.text);
                            final phoneNumber = phoneController.text;
                            final paymentMethodName =
                                selectedPaymentMethod == PaymentMethod.mtn
                                ? 'MTN'
                                : 'Airtel';

                            // Process payment through PayPack
                            final transactionResult = await _payPackService
                                .processPayment(
                                  amount: amount,
                                  phoneNumber: phoneNumber,
                                );

                            if (transactionResult['success'] == true) {
                              // Create payment record in Firestore
                              final payment = Payment(
                                id: '',
                                hireRequestId: widget.hireRequest.id,
                                amount: amount,
                                status: PaymentStatus.completed,
                                paymentDate: DateTime.now(),
                                paymentMethod: paymentMethodName,
                                transactionId:
                                    transactionResult['transactionId'],
                                notes: 'Payment processed via PayPack',
                                createdAt: DateTime.now(),
                              );

                              await _paymentService.createPayment(payment);

                              if (mounted) {
                                Navigator.pop(context);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Payment processed successfully!',
                                    ),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              }
                            } else {
                              throw Exception(
                                transactionResult['message'] ??
                                    'Payment failed',
                              );
                            }
                          } catch (e) {
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Payment failed: $e'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } finally {
                            setDialogState(() => isProcessing = false);
                          }
                        }
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Text(
                        'Process Payment',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showPaymentActionsDialog(Payment payment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Payment Actions'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (payment.status != PaymentStatus.completed)
              ListTile(
                leading: const Icon(Icons.check, color: Colors.green),
                title: const Text('Mark as Completed'),
                onTap: () {
                  Navigator.pop(context);
                  _updatePaymentStatus(payment.id, PaymentStatus.completed);
                },
              ),
            if (payment.status != PaymentStatus.failed)
              ListTile(
                leading: const Icon(Icons.close, color: Colors.red),
                title: const Text('Mark as Failed'),
                onTap: () {
                  Navigator.pop(context);
                  _updatePaymentStatus(payment.id, PaymentStatus.failed);
                },
              ),
            if (payment.status != PaymentStatus.refunded)
              ListTile(
                leading: const Icon(Icons.undo, color: Colors.blue),
                title: const Text('Mark as Refunded'),
                onTap: () {
                  Navigator.pop(context);
                  _updatePaymentStatus(payment.id, PaymentStatus.refunded);
                },
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete Payment'),
              onTap: () {
                Navigator.pop(context);
                _deletePayment(payment.id);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updatePaymentStatus(
    String paymentId,
    PaymentStatus status,
  ) async {
    setState(() => _isLoading = true);
    try {
      await _paymentService.updatePaymentStatus(paymentId, status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment marked as ${status.name}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating payment: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deletePayment(String paymentId) async {
    setState(() => _isLoading = true);
    try {
      await _paymentService.deletePayment(paymentId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error deleting payment: $e')));
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Payments for ${widget.hireRequest.helperName}'),
        // Only show add button if user is NOT a house helper
        actions: [
          if (!widget.isHouseHelper)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _showAddPaymentDialog,
            ),
        ],
      ),
      body: Column(
        children: [
          // Summary Card - Visible to both roles
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Payment Summary',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total Amount:'),
                      Text(
                        '${widget.hireRequest.totalAmount.toStringAsFixed(0)} FRW',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  StreamBuilder<List<Payment>>(
                    stream: _paymentsStream,
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return Text('Error: ${snapshot.error}');
                      }

                      if (!snapshot.hasData) {
                        return const LinearProgressIndicator();
                      }

                      final payments = snapshot.data!;
                      final paidAmount = payments
                          .where((p) => p.status == PaymentStatus.completed)
                          .fold(0.0, (sum, p) => sum + p.amount);

                      return Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Paid Amount:'),
                              Text(
                                '${paidAmount.toStringAsFixed(0)} FRW',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Balance:'),
                              Text(
                                '${(widget.hireRequest.totalAmount - paidAmount).toStringAsFixed(0)} FRW',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color:
                                      (widget.hireRequest.totalAmount -
                                              paidAmount) >
                                          0
                                      ? Colors.red
                                      : Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),

          // Payments List - Visible to both roles
          Expanded(
            child: StreamBuilder<List<Payment>>(
              stream: _paymentsStream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final payments = snapshot.data!;

                if (payments.isEmpty) {
                  return const Center(child: Text('No payments recorded yet'));
                }

                return ListView.builder(
                  itemCount: payments.length,
                  itemBuilder: (context, index) {
                    final payment = payments[index];
                    return _buildPaymentCard(payment);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentCard(Payment payment) {
    Color statusColor;
    switch (payment.status) {
      case PaymentStatus.pending:
        statusColor = Colors.orange;
      case PaymentStatus.completed:
        statusColor = Colors.green;
      case PaymentStatus.failed:
        statusColor = Colors.red;
      case PaymentStatus.refunded:
        statusColor = Colors.blue;
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${payment.amount.toStringAsFixed(0)} FRW',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: statusColor),
                  ),
                  child: Text(
                    payment.statusDisplayText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (payment.paymentMethod != null) ...[
              Text('Method: ${payment.paymentMethod!}'),
              const SizedBox(height: 4),
            ],
            if (payment.transactionId != null) ...[
              Text('Transaction ID: ${payment.transactionId!}'),
              const SizedBox(height: 4),
            ],
            Text(
              'Date: ${DateFormat('MMM dd, yyyy HH:mm').format(payment.paymentDate)}',
            ),
            if (payment.notes?.isNotEmpty ?? false) ...[
              const SizedBox(height: 8),
              Text(
                'Notes: ${payment.notes!}',
                style: const TextStyle(color: Colors.grey),
              ),
            ],
            // Only show actions button if user is NOT a house helper
            if (!widget.isHouseHelper) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => _showPaymentActionsDialog(payment),
                  child: const Text('Actions'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}