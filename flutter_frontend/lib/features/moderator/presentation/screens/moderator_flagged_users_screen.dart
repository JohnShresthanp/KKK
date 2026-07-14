import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/storage/secure_storage.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/moderator_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/admin_provider.dart';

class ModeratorFlaggedUsersScreen extends StatefulWidget {
  const ModeratorFlaggedUsersScreen({super.key});

  @override
  State<ModeratorFlaggedUsersScreen> createState() => _ModeratorFlaggedUsersScreenState();
}

class _ModeratorFlaggedUsersScreenState extends State<ModeratorFlaggedUsersScreen> {
  final ModeratorProvider _moderatorProvider = ModeratorProvider();
  final AdminProvider _adminProvider = AdminProvider();
  bool _isLoading = true;
  List<Map<String, dynamic>> _flaggedUsers = [];
  bool _isSuperAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkRole();
    _loadFlaggedUsers();
  }

  Future<void> _checkRole() async {
    final storage = SecureStorage();
    final userData = await storage.getUserData();
    if (userData == null) return;
    final data = jsonDecode(userData) as Map<String, dynamic>;
    final role = data['role'] as String? ?? 'user';
    setState(() {
      _isSuperAdmin = role == 'super_admin';
    });
  }

  Future<void> _loadFlaggedUsers() async {
    setState(() => _isLoading = true);
    await _moderatorProvider.loadFlaggedUsers();
    setState(() {
      _flaggedUsers = _moderatorProvider.flaggedUsers;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Flagged Users'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.textPrimaryFor(context),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AppColors.accent))
          : _flaggedUsers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person_off_outlined, size: 64, color: AppColors.textSecondaryFor(context)),
                      SizedBox(height: 16),
                      Text(
                        'No flagged users',
                        style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 16),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadFlaggedUsers,
                  color: AppColors.accent,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _flaggedUsers.length,
                    itemBuilder: (context, index) {
                      final user = _flaggedUsers[index];
                      return _buildUserCard(user);
                    },
                  ),
                ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceFor(context),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.surfaceFor(context),
                child: Text(
                  (user['username'] ?? 'U')[0].toUpperCase(),
                  style: TextStyle(color: AppColors.textPrimaryFor(context), fontSize: 18),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user['username'] ?? '',
                      style: TextStyle(color: AppColors.textPrimaryFor(context), fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    Text(
                      user['email'] ?? '',
                      style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 13),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.orange.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('FLAGGED', style: TextStyle(color: Colors.orange, fontSize: 11, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (_isSuperAdmin) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _unflagUser(user),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      side: const BorderSide(color: AppColors.accent),
                    ),
                    child: const Text('Unflag', style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _banUser(user),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                    child: const Text('Ban', style: TextStyle(fontSize: 13)),
                  ),
                ),
              ] else
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => _unflagUser(user),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      side: const BorderSide(color: AppColors.accent),
                    ),
                    child: const Text('Unflag', style: TextStyle(fontSize: 13)),
                  ),
                ),
              SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    final username = user['username'];
                    if (username != null) {
                      context.push('/profile/$username');
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondaryFor(context),
                    side: BorderSide(color: AppColors.textSecondaryFor(context)),
                  ),
                  child: const Text('View Profile', style: TextStyle(fontSize: 13)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _unflagUser(Map<String, dynamic> user) async {
    final userId = user['id'].toString();
    await _adminProvider.unflagUser(userId);
    _loadFlaggedUsers();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User unflagged'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _banUser(Map<String, dynamic> user) async {
    final userId = user['id'].toString();
    await _adminProvider.banUser(userId);
    _loadFlaggedUsers();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User banned'), backgroundColor: Colors.red),
      );
    }
  }
}
