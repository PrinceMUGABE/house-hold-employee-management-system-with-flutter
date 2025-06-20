import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../auth_service.dart';
import '../../models/user_role.dart';
import './manage_users.dart';
import './manage_hiring_requests.dart';
import './manage_payments.dart';
import './manage_house_helpers.dart';
import './my_profile.dart';
import '../login.dart';
import './manage_chats.dart';
import './dashboard.dart';

class AdminManageUsers extends StatefulWidget {
  const AdminManageUsers({super.key});

  @override
  State<AdminManageUsers> createState() => _AdminManageUsersState();
}

class _AdminManageUsersState extends State<AdminManageUsers> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  int _selectedIndex = 2; // Users is the second item in drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _isLoading = true;
  List<Map<String, dynamic>> _users = [];
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _verifyAdminRole();
    _loadUsers();
  }

  Future<void> _verifyAdminRole() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final role = await authService.getCurrentUserRole();

    if (role != UserRole.admin) {
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
      return;
    }
  }

  Future<void> _loadUsers() async {
    try {
      setState(() => _isLoading = true);

      final snapshot = await _firestore.collection('users').get();
      final users = snapshot.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList();

      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackbar('Failed to load users: ${e.toString()}');
    }
  }

  Future<void> _deleteUser(String userId) async {
    try {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Confirm Delete'),
          content: const Text('This will permanently delete the user account.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );

      if (confirmed != true) return;

      setState(() => _isLoading = true);
      await _firestore.collection('users').doc(userId).delete();
      
      setState(() {
        _users.removeWhere((user) => user['id'] == userId);
        _isLoading = false;
      });

      _showSuccessSnackbar('User deleted successfully');
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackbar('Failed to delete user: ${e.toString()}');
    }
  }

  void _showErrorSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  List<Map<String, dynamic>> get _filteredUsers {
    if (_searchQuery.isEmpty) return _users;
    final query = _searchQuery.toLowerCase();
    return _users.where((user) {
      return (user['fullName']?.toString().toLowerCase().contains(query) ?? false) ||
             (user['email']?.toString().toLowerCase().contains(query) ?? false) ||
             (user['role']?.toString().toLowerCase().contains(query) ?? false);
    }).toList();
  }

  Widget _buildUserList() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_filteredUsers.isEmpty) {
      return Center(
        child: Text(
          _searchQuery.isEmpty ? 'No users found' : 'No matching users found',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
      );
    }

    return ListView.builder(
      itemCount: _filteredUsers.length,
      itemBuilder: (context, index) => _buildUserListItem(_filteredUsers[index]),
    );
  }

  Widget _buildUserListItem(Map<String, dynamic> user) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getRoleColor(user['role']?.toString()).withOpacity(0.3),
          child: Text(
            (user['fullName']?.toString().isNotEmpty ?? false)
                ? user['fullName'].toString()[0].toUpperCase()
                : '?',
            style: TextStyle(
              color: Theme.of(context).primaryColor,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          user['fullName']?.toString() ?? '',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user['email']?.toString() ?? 'No Email'),
            const SizedBox(height: 4),
            Chip(
              label: Text(
                user['role']?.toString().toUpperCase() ?? 'UNKNOWN',
                style: const TextStyle(fontSize: 12),
              ),
              backgroundColor: _getRoleColor(user['role']?.toString()).withOpacity(0.2),
            ),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _deleteUser(user['id']),
        ),
        onTap: () {
          // Future enhancement: View user details
        },
      ),
    );
  }

  Color _getRoleColor(String? role) {
    switch (role) {
      case 'admin': return Colors.purple;
      case 'house_helper': return Colors.green;
      case 'house_holder': return Colors.blue;
      default: return Colors.grey;
    }
  }

  Widget _buildSearchField() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: TextField(
        decoration: InputDecoration(
          hintText: 'Search users...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Theme.of(context).primaryColor),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        ),
        onChanged: (value) => setState(() => _searchQuery = value),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      width: 280,
      child: Column(
        children: [
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor,
            ),
            accountName: const Text(
              'Admin Panel',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            accountEmail: const Text(
              'Administrator',
              style: TextStyle(fontSize: 14),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                Icons.admin_panel_settings,
                size: 40,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildDrawerItem(
                  icon: Icons.dashboard,
                  title: 'Dashboard',
                  index: 0,
                  route: const AdminDashboard(),
                ),
                _buildDrawerItem(
                  icon: Icons.people,
                  title: 'Users',
                  index: 1,
                  route: const AdminManageUsers(),
                ),
                _buildDrawerItem(
                  icon: Icons.people_outline,
                  title: 'House Helpers',
                  index: 2,
                  route: const AdminManageHouseHelpers(),
                ),
                _buildDrawerItem(
                  icon: Icons.work,
                  title: 'Hiring Requests',
                  index: 3,
                  route: const AdminManageHiringRequests(),
                ),
                // _buildDrawerItem(
                //   icon: Icons.payments,
                //   title: 'Payments',
                //   index: 4,
                //   route: const AdminManagePayments(),
                // ),
                // _buildDrawerItem(
                //   icon: Icons.chat,
                //   title: 'Chats',
                //   index: 5,
                //   route: const AdminManageChats(),
                // ),
                
                
                const Divider(height: 1),
                _buildDrawerItem(
                  icon: Icons.person,
                  title: 'My Profile',
                  index: 6,
                  route: const ProfilePage(),
                ),
                _buildDrawerItem(
                  icon: Icons.logout,
                  title: 'Logout',
                  index: 7,
                  isLogout: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required int index,
    Widget? route,
    bool isLogout = false,
  }) {
    final isSelected = _selectedIndex == index;
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
        borderRadius: BorderRadius.circular(8),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? Theme.of(context).primaryColor : null),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Theme.of(context).primaryColor : null,
          ),
        ),
        onTap: () async {
          Navigator.pop(context);
          
          if (isLogout) {
            final authService = Provider.of<AuthService>(context, listen: false);
            await authService.signout();
            if (mounted) {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const LoginPage()),
              );
            }
            return;
          }

          setState(() => _selectedIndex = index);
          
          if (route != null && ModalRoute.of(context)?.settings.name != '/${route.runtimeType}') {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => route),
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: AppBar(
        title: const Text('Manage Users'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadUsers,
            tooltip: 'Refresh',
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: Column(
        children: [
          _buildSearchField(),
          Expanded(child: _buildUserList()),
        ],
      ),
    );
  }
}