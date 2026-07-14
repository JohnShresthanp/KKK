import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/admin_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/dashboard_stat_card.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/action_tile.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final AdminProvider _provider = AdminProvider();

  @override
  void initState() {
    super.initState();
    _provider.addListener(_onProviderUpdate);
    _provider.loadDashboard();
  }

  void _onProviderUpdate() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _provider.removeListener(_onProviderUpdate);
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stats = _provider.stats;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _provider.loadDashboard,
          ),
        ],
      ),
      body: _provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
              onRefresh: _provider.loadDashboard,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text('Overview', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 10),
                  DashboardStatCard(
                    title: 'Total Users',
                    value: stats.totalUsers.toString(),
                    icon: Icons.people_outline,
                    color: AppColors.primary,
                    onTap: () => context.push('/admin/users'),
                  ),
                  const SizedBox(height: 10),
                  DashboardStatCard(
                    title: 'Moderators',
                    value: stats.totalModerators.toString(),
                    icon: Icons.shield_outlined,
                    color: AppColors.warning,
                  ),
                  const SizedBox(height: 10),
                  DashboardStatCard(
                    title: 'Admins',
                    value: stats.totalAdmins.toString(),
                    icon: Icons.admin_panel_settings_outlined,
                    color: AppColors.primary,
                  ),
                  const SizedBox(height: 10),
                  DashboardStatCard(
                    title: 'Movies',
                    value: stats.totalMovies.toString(),
                    icon: Icons.movie_outlined,
                    color: AppColors.accent,
                    onTap: () => context.push('/admin/movies'),
                  ),
                  const SizedBox(height: 10),
                  DashboardStatCard(
                    title: 'Reviews',
                    value: stats.totalReviews.toString(),
                    icon: Icons.rate_review_outlined,
                    color: AppColors.success,
                  ),
                  const SizedBox(height: 10),
                  DashboardStatCard(
                    title: 'Flagged Reviews',
                    value: stats.flaggedReviews.toString(),
                    icon: Icons.flag_outlined,
                    color: AppColors.error,
                    onTap: () => context.push('/admin/reviews'),
                  ),
                  const SizedBox(height: 10),
                  DashboardStatCard(
                    title: 'Flagged Users',
                    value: stats.flaggedUsers.toString(),
                    icon: Icons.person_off_outlined,
                    color: Colors.orange,
                    onTap: () => context.push('/admin/flagged_users'),
                  ),
                  const SizedBox(height: 10),
                  DashboardStatCard(
                    title: 'Pending Reports',
                    value: stats.pendingReports.toString(),
                    icon: Icons.report_outlined,
                    color: AppColors.warning,
                    onTap: () => context.push('/admin/reports'),
                  ),
                  const SizedBox(height: 10),
                  DashboardStatCard(
                    title: 'Recently Added Movies',
                    value: stats.recentMovies.toString(),
                    icon: Icons.new_releases_outlined,
                    color: AppColors.accent,
                  ),
                  const SizedBox(height: 28),
                  const Text('Quick Actions', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 10),
                  ActionTile(
                    icon: Icons.add_circle_outline,
                    title: 'Add Movie',
                    onTap: () => context.push('/admin/add_movie'),
                  ),
                  const SizedBox(height: 8),
                  ActionTile(
                    icon: Icons.people_outline,
                    title: 'Manage Users',
                    onTap: () => context.push('/admin/users'),
                  ),
                  const SizedBox(height: 8),
                  ActionTile(
                    icon: Icons.flag_outlined,
                    title: 'Flagged Reviews',
                    onTap: () => context.push('/admin/reviews'),
                  ),
                  const SizedBox(height: 8),
                  ActionTile(
                    icon: Icons.person_off_outlined,
                    title: 'Flagged Users',
                    onTap: () => context.push('/admin/flagged_users'),
                  ),
                  const SizedBox(height: 8),
                  ActionTile(
                    icon: Icons.report_outlined,
                    title: 'Reported Reviews',
                    onTap: () => context.push('/admin/reports'),
                  ),
                  const SizedBox(height: 8),
                  ActionTile(
                    icon: Icons.movie_outlined,
                    title: 'Manage Movies',
                    onTap: () => context.push('/admin/movies'),
                  ),
                ],
              ),
            ),
    );
  }
}
