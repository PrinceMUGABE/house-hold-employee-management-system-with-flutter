import 'package:flutter/material.dart';
import 'package:employement_management_app/models/hire_request.dart';
import 'package:employement_management_app/services/hire_request_services.dart';
import 'package:employement_management_app/pages/house_holder/my_payments.dart';
import 'package:employement_management_app/pages/house_holder/chat_page.dart';

class HireRequestDetailsPage extends StatefulWidget {
  final HireRequest hireRequest;

  const HireRequestDetailsPage({super.key, required this.hireRequest});

  @override
  State<HireRequestDetailsPage> createState() => _HireRequestDetailsPageState();
}

class _HireRequestDetailsPageState extends State<HireRequestDetailsPage>
    with SingleTickerProviderStateMixin {
  late HireRequest _currentRequest;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isEditing = false;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _notesController = TextEditingController();

  // Add the service instance
  final HireRequestService _hireRequestService = HireRequestService();
  bool _isUpdating = false; // Add loading state

  @override
  void initState() {
    super.initState();
    _currentRequest = widget.hireRequest;
    _notesController.text = _currentRequest.notes ?? '';

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Color _getStatusColor() {
    switch (_currentRequest.status) {
      case HireStatus.pending:
        return Colors.orange.shade600;
      case HireStatus.ongoing:
        return Colors.blue.shade600;
      case HireStatus.finished:
        return Colors.green.shade600;
      case HireStatus.canceled:
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  IconData _getStatusIcon() {
    switch (_currentRequest.status) {
      case HireStatus.pending:
        return Icons.access_time;
      case HireStatus.ongoing:
        return Icons.work;
      case HireStatus.finished:
        return Icons.check_circle;
      case HireStatus.canceled:
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  List<HireStatus> _getAvailableStatusTransitions() {
    switch (_currentRequest.status) {
      case HireStatus.pending:
        return [HireStatus.ongoing, HireStatus.canceled];
      case HireStatus.ongoing:
        return [HireStatus.finished, HireStatus.canceled];
      case HireStatus.finished:
      case HireStatus.canceled:
      default:
        return [];
    }
  }

  void _showStatusUpdateDialog() {
    final availableStatuses = _getAvailableStatusTransitions();
    if (availableStatuses.isEmpty) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: availableStatuses.map((status) {
            return ListTile(
              leading: Icon(_getStatusIconForStatus(status)),
              title: Text(_getStatusDisplayText(status)),
              onTap: () {
                Navigator.pop(context);
                _updateStatus(status);
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  // Fixed method to update status in Firestore
  Future<void> _updateStatus(HireStatus newStatus) async {
    if (_isUpdating) return; // Prevent multiple simultaneous updates

    setState(() {
      _isUpdating = true;
    });

    try {
      // Update in Firestore first
      await _hireRequestService.updateHireRequestStatus(
        _currentRequest.id!,
        newStatus,
      );

      // Update local state only after successful Firestore update
      setState(() {
        _currentRequest = _currentRequest.copyWith(status: newStatus);
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Status updated to ${_getStatusDisplayText(newStatus)}',
            ),
            backgroundColor: _getStatusColorForStatus(newStatus),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update status: ${e.toString()}'),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  // Fixed method to update notes in Firestore
  Future<void> _updateNotes() async {
    if (!_formKey.currentState!.validate() || _isUpdating) return;

    setState(() {
      _isUpdating = true;
    });

    try {
      // Create updated request with new notes
      final updatedRequest = _currentRequest.copyWith(
        notes: _notesController.text.trim(),
      );

      // Update in Firestore first
      await _hireRequestService.updateHireRequest(updatedRequest);

      // Update local state only after successful Firestore update
      setState(() {
        _currentRequest = updatedRequest;
        _isEditing = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Notes updated successfully'),
            backgroundColor: Colors.green.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update notes: ${e.toString()}'),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isUpdating = false;
        });
      }
    }
  }

  String _getStatusDisplayText(HireStatus status) {
    switch (status) {
      case HireStatus.pending:
        return 'Pending';
      case HireStatus.ongoing:
        return 'Ongoing';
      case HireStatus.finished:
        return 'Completed';
      case HireStatus.canceled:
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  IconData _getStatusIconForStatus(HireStatus status) {
    switch (status) {
      case HireStatus.pending:
        return Icons.access_time;
      case HireStatus.ongoing:
        return Icons.work;
      case HireStatus.finished:
        return Icons.check_circle;
      case HireStatus.canceled:
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  Color _getStatusColorForStatus(HireStatus status) {
    switch (status) {
      case HireStatus.pending:
        return Colors.orange.shade600;
      case HireStatus.ongoing:
        return Colors.blue.shade600;
      case HireStatus.finished:
        return Colors.green.shade600;
      case HireStatus.canceled:
        return Colors.red.shade600;
      default:
        return Colors.grey.shade600;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hire Details',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            Text(
              _currentRequest.helperName,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _isUpdating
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
                    : Icon(
                        _isEditing ? Icons.save_rounded : Icons.edit_rounded,
                        key: ValueKey(_isEditing),
                        color: Colors.white,
                      ),
              ),
              onPressed: _isUpdating
                  ? null
                  : () {
                      if (_isEditing) {
                        _updateNotes(); // Call the fixed method
                      } else {
                        setState(() => _isEditing = true);
                      }
                    },
              style: IconButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            children: [
              // Header Section with Status
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                  child: Column(
                    children: [
                      // Status Badge
                      GestureDetector(
                        onTap:
                            (_getAvailableStatusTransitions().isNotEmpty &&
                                !_isUpdating)
                            ? _showStatusUpdateDialog
                            : null,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(),
                            borderRadius: BorderRadius.circular(25),
                            boxShadow: [
                              BoxShadow(
                                color: _getStatusColor().withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (_isUpdating) ...[
                                const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                              ] else ...[
                                Icon(
                                  _getStatusIcon(),
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ],
                              const SizedBox(width: 8),
                              Text(
                                _currentRequest.statusDisplayText,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              if (_getAvailableStatusTransitions().isNotEmpty &&
                                  !_isUpdating) ...[
                                const SizedBox(width: 8),
                                const Icon(
                                  Icons.edit,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Total Amount Highlight
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            const Text(
                              'Total Amount',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$${_currentRequest.totalAmount.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Content Section
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Helper Info Card
                    _buildModernCard(
                      title: 'Helper Information',
                      icon: Icons.person_rounded,
                      color: Colors.blue.shade600,
                      child: Column(
                        children: [
                          _buildInfoTile(
                            icon: Icons.person_outline,
                            label: 'Name',
                            value: _currentRequest.helperName,
                          ),
                          const Divider(height: 20),
                          _buildInfoTile(
                            icon: Icons.phone_outlined,
                            label: 'Phone',
                            value: _currentRequest.helperPhone,
                            isClickable: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Job Details Card - Fixed Layout
                    _buildModernCard(
                      title: 'Job Details',
                      icon: Icons.work_outline_rounded,
                      color: Colors.orange.shade600,
                      child: Column(
                        children: [
                          // First Row
                          Row(
                            children: [
                              Expanded(
                                child: _buildDetailItem(
                                  'Start Date',
                                  _formatDate(_currentRequest.startDate),
                                  Icons.calendar_today,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildDetailItem(
                                  'End Date',
                                  _formatDate(_currentRequest.endDate),
                                  Icons.event,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Second Row
                          Row(
                            children: [
                              Expanded(
                                child: _buildDetailItem(
                                  'Daily Hours',
                                  '${_currentRequest.hoursPerDay} hrs',
                                  Icons.schedule,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildDetailItem(
                                  'Start Time',
                                  _currentRequest.startTime,
                                  Icons.access_time,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Third Row - Hourly Rate (full width)
                          _buildDetailItem(
                            'Hourly Rate',
                            '\$${_currentRequest.hourlyRate}',
                            Icons.attach_money,
                          ),

                          const SizedBox(height: 16),
                          _buildInfoTile(
                            icon: Icons.location_on_outlined,
                            label: 'Work Address',
                            value: _currentRequest.workAddress,
                            isAddress: true,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Activities Card
                    _buildModernCard(
                      title: 'Selected Activities',
                      icon: Icons.list_alt_rounded,
                      color: Colors.green.shade600,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _currentRequest.activities.map((activity) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.green.shade100,
                                  Colors.green.shade50,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: Colors.green.shade200,
                                width: 1,
                              ),
                            ),
                            child: Text(
                              activity.replaceAll('_', ' ').toUpperCase(),
                              style: TextStyle(
                                color: Colors.green.shade700,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Notes Section
                    _buildModernCard(
                      title: 'Additional Notes',
                      icon: Icons.note_alt_outlined,
                      color: Colors.purple.shade600,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _isEditing
                            ? Form(
                                key: _formKey,
                                child: TextFormField(
                                  controller: _notesController,
                                  maxLines: 4,
                                  enabled:
                                      !_isUpdating, // Disable during update
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey.shade100,
                                    hintText: 'Enter any additional notes...',
                                    contentPadding: const EdgeInsets.all(16),
                                  ),
                                ),
                              )
                            : Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  _currentRequest.notes ?? 'No notes provided',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            label: 'Chat with',
                            icon: Icons.chat_bubble_outline_rounded,
                            isPrimary: true,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ChatPage(hireRequest: _currentRequest),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildActionButton(
                            label: 'View Payments',
                            icon: Icons.receipt_long_outlined,
                            isPrimary: false,
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PaymentDetailsPage(
                                    hireRequest: _currentRequest,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModernCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: Colors.white, size: 20),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(20), child: child),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String label,
    required String value,
    bool isClickable = false,
    bool isAddress = false,
  }) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: Colors.grey.shade600, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isClickable ? Colors.blue.shade600 : Colors.black87,
                ),
              ),
            ],
          ),
        ),
        if (isClickable || isAddress)
          Icon(
            isAddress ? Icons.open_in_new : Icons.phone,
            color: Colors.blue.shade600,
            size: 18,
          ),
      ],
    );
  }

  Widget _buildDetailItem(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: Colors.grey.shade600),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required bool isPrimary,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        gradient: isPrimary
            ? LinearGradient(
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.primary.withOpacity(0.8),
                ],
              )
            : null,
        color: isPrimary ? null : Colors.white,
        borderRadius: BorderRadius.circular(25),
        border: isPrimary
            ? null
            : Border.all(
                color: Theme.of(context).colorScheme.primary,
                width: 2,
              ),
        boxShadow: [
          BoxShadow(
            color: isPrimary
                ? Theme.of(context).colorScheme.primary.withOpacity(0.3)
                : Colors.grey.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                color: isPrimary
                    ? Colors.white
                    : Theme.of(context).colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  color: isPrimary
                      ? Colors.white
                      : Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
