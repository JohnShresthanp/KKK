import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/dashboard_stat_card.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/action_tile.dart';

class ModeratorDashboardScreen extends StatelessWidget {
  const ModeratorDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Moderator Dashboard')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Your Stats', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          DashboardStatCard(
            title: 'Movies Added',
            value: '0',
            icon: Icons.movie_outlined,
            color: AppColors.accent,
          ),
          const SizedBox(height: 10),
          DashboardStatCard(
            title: 'Reviews Flagged',
            value: '0',
            icon: Icons.flag_outlined,
            color: AppColors.error,
          ),
          const SizedBox(height: 10),
          DashboardStatCard(
            title: 'Pending Flags',
            value: '0',
            icon: Icons.pending_actions_outlined,
            color: AppColors.warning,
          ),
          const SizedBox(height: 28),
          const Text('Quick Actions', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          const SizedBox(height: 10),
          ActionTile(
            icon: Icons.add_circle_outline,
            title: 'Add Movie',
            onTap: () => context.push('/moderator/add_movie'),
          ),
          const SizedBox(height: 8),
          ActionTile(
            icon: Icons.flag_outlined,
            title: 'Flagged Reviews',
            onTap: () => context.push('/moderator/flagged_reviews'),
          ),
          const SizedBox(height: 8),
          ActionTile(
            icon: Icons.person_off_outlined,
            title: 'Flagged Users',
            onTap: () => context.push('/moderator/flagged_users'),
          ),
        ],
      ),
    );
  }
}
