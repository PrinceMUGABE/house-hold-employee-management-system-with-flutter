// main_dashboard.dart (Updated with better error handling)
import 'package:employement_management_app/pages/house_holder/messages.dart' show HouseHolderMessagesPage;
import 'package:flutter/material.dart';
import 'package:employement_management_app/pages/auth_service.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../../services/hire_request_services.dart';
import '../../services/payments_service.dart';
import '../../models/hire_request.dart';
import '../../models/payments.dart';
import '../../models/house_helper_profile.dart';

// Import the new widgets
import '../../widgets/bottom_navigations.dart';
// import '../../widgets/header_actions.dart';

// Import your page widgets
import '../login.dart';
import './my_profile.dart';
import './find_helpers.dart';
import './my_hires.dart';
import './settings.dart';
import './all_payments.dart';


class HouseHolderDashboard extends StatefulWidget {
  const HouseHolderDashboard({super.key});

  @override
  State<HouseHolderDashboard> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<HouseHolderDashboard> {
  final HireRequestService _hireRequestService = HireRequestService();
  final PaymentService _paymentService = PaymentService();
  final AuthService _authService = AuthService();
  final HouseHelperService _houseHelperService = HouseHelperService();

  late Stream<List<HireRequest>> _hireRequestsStream;
  late Stream<List<Payment>> _paymentsStream;
  // late Stream<HouseHelperProfile?> _favoriteHelpersStream;
  late Stream<List<HouseHelperProfile>> _favoriteHelpersStream;

  @override
  void initState() {
    super.initState();
    final user = _authService.currentUser;
    if (user != null) {
      _hireRequestsStream = _hireRequestService.streamHireRequestsByEmployer(
        user.uid,
      );
      _paymentsStream = _paymentService.streamPaymentsByHireRequest(user.uid);
      _favoriteHelpersStream =
          _getFavoriteHelpersStream(); // MODIFY: Remove parameter
    } else {
      _hireRequestsStream = Stream.value([]);
      _paymentsStream = Stream.value([]);
      _favoriteHelpersStream = Stream.value([]); // MODIFY: Return empty list
    }
  }

  Stream<List<HouseHelperProfile>> _getFavoriteHelpersStream() {
    return Stream.fromFuture(_getRandomHouseHelpers());
  }

  Future<List<HouseHelperProfile>> _getRandomHouseHelpers() async {
    try {
      // Get all house helpers
      final allHelpers = await _houseHelperService.getAllProfiles();

      // Shuffle and take first 5
      if (allHelpers.isNotEmpty) {
        allHelpers.shuffle();
        return allHelpers.take(5).toList();
      }
      return [];
    } catch (e) {
      print('Error fetching random house helpers: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.primary,
              Theme.of(context).colorScheme.primary.withOpacity(0.1),
            ],
            stops: const [0.0, 0.3],
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(context),

              // Main Content
              Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildStatsSection(context),
                      const SizedBox(height: 30),
                      _buildQuickActionsSection(context),
                      const SizedBox(height: 30),
                      _buildRecentHiresSection(context),
                      const SizedBox(height: 30),

                      const SizedBox(height: 30),
                      _buildFavoriteHelpersSection(context),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: 0,
        onTap: (index) {
          // Handle navigation based on index
          switch (index) {
            case 0:
              // Already on home, do nothing
              break;
            case 1:
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FindHelpersPage(),
                ),
              );
              break;
            case 2:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MyHiresPage()),
              );
              break;
            case 3:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfilePage()),
              );
              break;
            case 4:
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
              break;
          }
        },
      ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    return Consumer<AuthService>(
      builder: (context, authService, child) {
        final user = authService.currentUser;
        final firstName = user?.displayName?.split(' ').first ?? 'User';

        return Container(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Add HeaderActions here
              // const HeaderActions(),
              const SizedBox(height: 20),
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundColor: Colors.white,
                    child: user?.photoURL != null
                        ? ClipOval(
                            child: CachedNetworkImage(
                              imageUrl: user!.photoURL!,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                              placeholder: (context, url) =>
                                  const CircularProgressIndicator(),
                              errorWidget: (context, url, error) =>
                                  const Icon(Icons.person),
                            ),
                          )
                        : const Icon(
                            Icons.person,
                            size: 25,
                            color: Colors.grey,
                          ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          firstName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatCard(
    BuildContext context, {
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context) {
    return StreamBuilder<List<HireRequest>>(
      stream: _hireRequestsStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return _buildErrorWidget('Failed to load stats');
        }

        if (!snapshot.hasData) {
          return _buildLoadingStats();
        }

        final hireRequests = snapshot.data ?? [];

        // Calculate stats - now including canceled hires
        final totalHires = hireRequests.length;
        final completedHires = hireRequests
            .where((r) => r.status == HireStatus.finished)
            .length;
        final pendingHires = hireRequests
            .where((r) => r.status == HireStatus.pending)
            .length;
        final ongoingHires = hireRequests
            .where((r) => r.status == HireStatus.ongoing)
            .length;
        final canceledHires = hireRequests
            .where((r) => r.status == HireStatus.canceled)
            .length;

        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    icon: Icons.assignment,
                    value: totalHires.toString(),
                    label: 'Total Hires',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildStatCard(
                    context,
                    icon: Icons.check_circle,
                    value: completedHires.toString(),
                    label: 'Completed',
                    color: Colors.green,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    icon: Icons.schedule,
                    value: '$ongoingHires/$pendingHires',
                    label: 'Active/Pending',
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: _buildStatCard(
                    context,
                    icon: Icons.cancel,
                    value: canceledHires.toString(),
                    label: 'Canceled',
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoadingStats() {
    return Row(
      children: [
        Expanded(child: _buildShimmerStatCard()),
        const SizedBox(width: 15),
        Expanded(child: _buildShimmerStatCard()),
        const SizedBox(width: 15),
        Expanded(child: _buildShimmerStatCard()),
      ],
    );
  }

  Widget _buildShimmerStatCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Container(width: 24, height: 24, color: Colors.white),
            const SizedBox(height: 8),
            Container(width: 30, height: 20, color: Colors.white),
            const SizedBox(height: 4),
            Container(width: 60, height: 12, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 1.2,
          children: [
            _buildActionCard(
              context,
              icon: Icons.add,
              label: 'Hire New House Helper',
              subtitle: 'Find helpers quickly',
              color: Colors.blue,
              gradient: [Colors.blue.shade400, Colors.blue.shade600],
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FindHelpersPage(),
                  ),
                );
              },
            ),
            // _buildActionCard(
            //   context,
            //   icon: Icons.payment,
            //   label: 'Make Payment',
            //   subtitle: 'Pay for services',
            //   color: Colors.green,
            //   gradient: [Colors.green.shade400, Colors.green.shade600],
            //   onTap: () {
            //     Navigator.push(
            //       context,
            //       MaterialPageRoute(builder: (context) => const MyAllPayments()),
            //     );
            //   },
            // ),
            _buildActionCard(
              context,
              icon: Icons.message,
              label: 'Messages',
              subtitle: 'Chat with helpers',
              color: Colors.purple,
              gradient: [Colors.purple.shade400, Colors.purple.shade600],
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const HouseHolderMessagesPage()),
                );
              },
            ),
            _buildActionCard(
              context,
              icon: Icons.star,
              label: 'Hiring',
              subtitle: 'Your saved hirings',
              color: Colors.orange,
              gradient: [Colors.orange.shade400, Colors.orange.shade600],
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MyHiresPage()),
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCard(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String subtitle,
    required Color color,
    required List<Color> gradient,
    VoidCallback? onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 32, color: Colors.white),
                const SizedBox(height: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.8),
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentHiresSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recent Hires',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MyHiresPage()),
                );
              },
              child: const Text('View All'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        StreamBuilder<List<HireRequest>>(
          stream: _hireRequestsStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildErrorWidget('Failed to load recent hires');
            }

            if (!snapshot.hasData) {
              return _buildLoadingHires();
            }

            final hireRequests = snapshot.data ?? [];
            final recentHires = hireRequests.take(3).toList();

            if (recentHires.isEmpty) {
              return _buildEmptyState(
                icon: Icons.work_outline,
                message: 'No recent hires',
                actionText: 'Find Helpers',
                onAction: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const FindHelpersPage(),
                    ),
                  );
                },
              );
            }

            return Column(
              children: [
                ...recentHires.map((hire) => _buildHireItem(context, hire)),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildLoadingHires() {
    return Column(
      children: [
        _buildShimmerHireItem(),
        const SizedBox(height: 12),
        _buildShimmerHireItem(),
      ],
    );
  }

  Widget _buildShimmerHireItem() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    height: 16,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 12,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
            Container(width: 60, height: 12, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildHireItem(BuildContext context, HireRequest hire) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getStatusColor(hire.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getStatusIcon(hire.status),
              color: _getStatusColor(hire.status),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  hire.helperName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${hire.startDate.day}/${hire.startDate.month}/${hire.startDate.year} - ${hire.endDate.day}/${hire.endDate.month}/${hire.endDate.year}',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  hire.activities.join(', '),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: _getStatusColor(hire.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getStatusColor(hire.status).withOpacity(0.3),
              ),
            ),
            child: Text(
              hire.statusDisplayText,
              style: TextStyle(
                color: _getStatusColor(hire.status),
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(HireStatus status) {
    switch (status) {
      case HireStatus.pending:
        return Colors.orange;
      case HireStatus.ongoing:
        return Colors.blue;
      case HireStatus.finished:
        return Colors.green;
      case HireStatus.canceled:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(HireStatus status) {
    switch (status) {
      case HireStatus.pending:
        return Icons.schedule;
      case HireStatus.ongoing:
        return Icons.work;
      case HireStatus.finished:
        return Icons.check_circle;
      case HireStatus.canceled:
        return Icons.cancel;
    }
  }

  Widget _buildLoadingPayments() {
    return Column(
      children: [
        _buildShimmerPaymentItem(),
        const SizedBox(height: 12),
        _buildShimmerPaymentItem(),
      ],
    );
  }

  Widget _buildShimmerPaymentItem() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(width: 120, height: 16, color: Colors.white),
                const SizedBox(height: 4),
                Container(width: 80, height: 12, color: Colors.white),
              ],
            ),
            Container(width: 60, height: 16, color: Colors.white),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentItem(Payment payment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Payment #${payment.id.substring(0, 6)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${payment.paymentDate.day}/${payment.paymentDate.month}/${payment.paymentDate.year}',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'RWF ${payment.amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getPaymentStatusColor(
                    payment.status,
                  ).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  payment.statusDisplayText,
                  style: TextStyle(
                    color: _getPaymentStatusColor(payment.status),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getPaymentStatusColor(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.pending:
        return Colors.orange;
      case PaymentStatus.completed:
        return Colors.green;
      case PaymentStatus.failed:
        return Colors.red;
      case PaymentStatus.refunded:
        return Colors.blue;
    }
  }


  Widget _buildLoadingHelpers() {
    return SizedBox(
      height: 200,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [_buildShimmerHelperCard(), _buildShimmerHelperCard()],
      ),
    );
  }

  Widget _buildShimmerHelperCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: 180,
        margin: const EdgeInsets.only(right: 16),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Spacer(),
                    Container(width: 60, height: 20, color: Colors.white),
                  ],
                ),
                const SizedBox(height: 12),
                Container(width: 100, height: 16, color: Colors.white),
                const SizedBox(height: 8),
                Container(width: 120, height: 12, color: Colors.white),
                const SizedBox(height: 8),
                Container(width: 80, height: 12, color: Colors.white),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHelperCard(HouseHelperProfile helper) {
  return Container(
    width: 180,
    margin: const EdgeInsets.only(right: 16),
    child: Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12), // Reduced padding from 16 to 12
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Added to prevent overflow
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18, // Reduced from 20
                  backgroundColor: Colors.grey.shade200,
                  child: helper.profileImageUrl != null
                      ? ClipOval(
                          child: CachedNetworkImage(
                            imageUrl: helper.profileImageUrl!,
                            width: 36, // Reduced from 40
                            height: 36, // Reduced from 40
                            fit: BoxFit.cover,
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.person),
                          ),
                        )
                      : const Icon(Icons.person, size: 18), // Added size
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),

                ),
              ],
            ),
            const SizedBox(height: 8), // Reduced from 12
            Text(
              helper.fullName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13, // Reduced from 14
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              helper.services.join(', '),
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11), // Reduced from 12
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'RWF ${helper.hourlyRate.toStringAsFixed(2)}/hr',
              style: TextStyle(
                fontSize: 11, // Reduced from 12
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            // const SizedBox(height: 8), // Reduced from 12
            // SizedBox(
            //   width: double.infinity,
            //   child: ElevatedButton(
            //     onPressed: () {
            //       // View helper profile
            //     },
            //     style: ElevatedButton.styleFrom(
            //       padding: const EdgeInsets.symmetric(vertical: 6), // Reduced from 8
            //       shape: RoundedRectangleBorder(
            //         borderRadius: BorderRadius.circular(8),
            //       ),
            //     ),
            //     child: const Text(
            //       'Hire Again',
            //       style: TextStyle(fontSize: 11), // Reduced from 12
            //     ),
            //   ),
            // ),
          
          
          ],
        ),
      ),
    ),
  );
}

Widget _buildFavoriteHelpersSection(BuildContext context) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Favorite Helpers',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const FindHelpersPage(),
                ),
              );
            },
            child: const Text('View All'),
          ),
        ],
      ),
      const SizedBox(height: 12), // Reduced from 16
      StreamBuilder<List<HouseHelperProfile>>(
        stream: _favoriteHelpersStream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return _buildErrorWidget('Failed to load favorite helpers');
          }

          if (!snapshot.hasData) {
            return _buildLoadingHelpers();
          }

          final helpers = snapshot.data ?? [];

          if (helpers.isEmpty) {
            return _buildEmptyState(
              icon: Icons.favorite_border,
              message: 'No favorite helpers yet',
              actionText: 'Find Helpers',
              onAction: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const FindHelpersPage(),
                  ),
                );
              },
            );
          }

          return SizedBox(
            height: 190, // Reduced from 200
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: helpers.length,
              itemBuilder: (context, index) {
                return _buildHelperCard(helpers[index]);
              },
            ),
          );
        },
      ),
    ],
  );
}

Widget _buildEmptyState({
    required IconData icon,
    required String message,
    required String actionText,
    required VoidCallback onAction,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            message,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onAction,
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(actionText),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade400),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: Colors.red.shade600, fontSize: 14),
            ),
          ),
          TextButton(
            onPressed: () {
              setState(() {});
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
