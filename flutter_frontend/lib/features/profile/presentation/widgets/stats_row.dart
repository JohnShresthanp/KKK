import 'package:flutter/material.dart';
import '../theme/profile_theme.dart';

class StatsRow extends StatelessWidget {
  final int films;
  final int following;
  final int followers;
  final VoidCallback? onFollowingTap;
  final VoidCallback? onFollowersTap;

  const StatsRow({
    super.key,
    required this.films,
    required this.following,
    required this.followers,
    this.onFollowingTap,
    this.onFollowersTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: ProfileTheme.pagePadding,
        vertical: 20,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: GestureDetector(
              onTap: null,
              child: _buildStat(films.toString(), 'FILMS'),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: onFollowingTap,
              child: _buildStat(following.toString(), 'FOLLOWING'),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: onFollowersTap,
              child: _buildStat(followers.toString(), 'FOLLOWERS'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: ProfileTheme.statNumber,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: ProfileTheme.statLabel,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
