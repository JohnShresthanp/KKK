import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/profile_theme.dart';

class StatsRow extends StatelessWidget {
  final int films;
  final int following;
  final int followers;
  final int reviews;
  final VoidCallback? onFollowingTap;
  final VoidCallback? onFollowersTap;

  const StatsRow({
    super.key,
    required this.films,
    required this.following,
    required this.followers,
    required this.reviews,
    this.onFollowingTap,
    this.onFollowersTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          GestureDetector(
            onTap: onFollowingTap,
            child: _buildStat(context, following.toString(), 'FOLLOWING'),
          ),
          GestureDetector(
            onTap: onFollowersTap,
            child: _buildStat(context, followers.toString(), 'FOLLOWERS'),
          ),
          _buildStat(context, films.toString(), 'FILMS'),
          _buildStat(context, reviews.toString(), 'REVIEWS'),
        ],
      ),
    );
  }

  Widget _buildStat(BuildContext context, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: ProfileTheme.primaryText(context),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 8,
            fontWeight: FontWeight.w500,
            color: ProfileTheme.greyText(context),
            letterSpacing: 0.8,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
