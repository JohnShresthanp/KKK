import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/admin_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/user_card.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/admin_search_bar.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/filter_bar.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/confirmation_dialog.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final AdminProvider _provider = AdminProvider();
  final _searchController = TextEditingController();
  String _selectedRoleFilter = 'All';

  static const List<String> _roleFilters = ['All', 'User', 'Moderator', 'Admin'];

  @override
  void initState() {
    super.initState();
    _provider.addListener(_onProviderUpdate);
    _provider.loadUsers();
  }

  void _onProviderUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderUpdate);
    _provider.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final role = _selectedRoleFilter == 'All' ? null : _selectedRoleFilter.toLowerCase();
    _provider.loadUsers(search: query, role: role);
  }

  void _onRoleFilter(String role) {
    setState(() => _selectedRoleFilter = role);
    final r = role == 'All' ? null : role.toLowerCase();
    _provider.loadUsers(search: _searchController.text, role: r);
  }

  Future<void> _showPromoteDialog(int userId, String currentRole) async {
    final roles = ['user', 'moderator', 'admin'].where((r) => r != currentRole).toList();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        backgroundColor: AppColors.surfaceFor(context),
        title: Text('Change Role', style: TextStyle(color: AppColors.textPrimaryFor(context))),
        children: roles.map((role) => SimpleDialogOption(
          onPressed: () => Navigator.of(context).pop(role),
          child: Text(
            role[0].toUpperCase() + role.substring(1),
            style: TextStyle(color: AppColors.textPrimaryFor(context)),
          ),
        )).toList(),
      ),
    );
    if (result != null) {
      final confirmed = await ConfirmationDialog.show(
        context: context,
        title: 'Change Role',
        message: 'Change user role to ${result.toUpperCase()}?',
        confirmText: 'Confirm',
        confirmColor: AppColors.primary,
      );
      if (confirmed) {
        await _provider.promoteUser(userId.toString(), result);
      }
    }
  }

  Future<void> _banUser(int userId, String username) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Ban User',
      message: 'Are you sure you want to ban $username? This action can be reversed.',
      confirmText: 'Ban',
    );
    if (confirmed) {
      await _provider.banUser(userId.toString());
    }
  }

  Future<void> _unbanUser(int userId, String username) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Unban User',
      message: 'Are you sure you want to unban $username?',
      confirmText: 'Unban',
      confirmColor: AppColors.success,
    );
    if (confirmed) {
      await _provider.unbanUser(userId.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('User Management')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: AdminSearchBar(
              controller: _searchController,
              hintText: 'Search users...',
              onChanged: _onSearch,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: FilterBar(
              options: _roleFilters,
              selected: _selectedRoleFilter,
              onSelected: _onRoleFilter,
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: _provider.isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : _provider.users.isEmpty
                    ? Center(
                        child: Text('No users found', style: TextStyle(color: AppColors.textSecondaryFor(context))),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _provider.loadUsers(),
                        child: ListView.separated(
                          padding: const EdgeInsets.all(16),
                          itemCount: _provider.users.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, index) {
                            final user = _provider.users[index];
                            return UserCard(
                              user: user,
                              onTap: () => context.push('/profile/${user.username}'),
                              actions: [
                                TextButton.icon(
                                  onPressed: () => _showPromoteDialog(user.id, user.role),
                                  icon: const Icon(Icons.swap_horiz, size: 16),
                                  label: const Text('Role', style: TextStyle(fontSize: 12)),
                                  style: TextButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (user.isBanned)
                                  TextButton.icon(
                                    onPressed: () => _unbanUser(user.id, user.username),
                                    icon: const Icon(Icons.check_circle_outline, size: 16),
                                    label: const Text('Unban', style: TextStyle(fontSize: 12)),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.success,
                                      backgroundColor: AppColors.success.withValues(alpha: 0.1),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  )
                                else
                                  TextButton.icon(
                                    onPressed: () => _banUser(user.id, user.username),
                                    icon: const Icon(Icons.block, size: 16),
                                    label: const Text('Ban', style: TextStyle(fontSize: 12)),
                                    style: TextButton.styleFrom(
                                      foregroundColor: AppColors.error,
                                      backgroundColor: AppColors.error.withValues(alpha: 0.1),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
