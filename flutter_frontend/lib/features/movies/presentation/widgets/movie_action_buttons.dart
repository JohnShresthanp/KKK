import 'package:flutter/material.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/widgets/primary_button.dart';

class MovieActionButtons extends StatelessWidget {
  final bool isWatched;
  final bool isWatchlist;
  final bool isLiked;
  final bool watchedLoading;
  final bool watchlistLoading;
  final bool likeLoading;
  final VoidCallback onToggleWatched;
  final VoidCallback onToggleWatchlist;
  final VoidCallback onToggleLike;
  final VoidCallback onWriteReview;
  final VoidCallback onAddToList;

  const MovieActionButtons({
    super.key,
    required this.isWatched,
    required this.isWatchlist,
    required this.isLiked,
    required this.watchedLoading,
    required this.watchlistLoading,
    required this.likeLoading,
    required this.onToggleWatched,
    required this.onToggleWatchlist,
    required this.onToggleLike,
    required this.onWriteReview,
    required this.onAddToList,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        PrimaryButton(
          text: isWatched ? 'Write a Review' : 'Watch to Review',
          onPressed: isWatched ? onWriteReview : () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Mark as watched first to write a review'),
                backgroundColor: AppColors.warning,
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildOutlinedButton(
                context,
                isLoading: watchedLoading,
                isActive: isWatched,
                activeIcon: Icons.check_circle,
                inactiveIcon: Icons.check_circle_outline,
                activeLabel: 'Watched',
                inactiveLabel: 'Mark Watched',
                onPressed: onToggleWatched,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildOutlinedButton(
                context,
                isLoading: watchlistLoading,
                isActive: isWatchlist,
                activeIcon: Icons.bookmark,
                inactiveIcon: Icons.bookmark_border,
                activeLabel: 'In Watchlist',
                inactiveLabel: 'Add to Watchlist',
                onPressed: onToggleWatchlist,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildFullWidthButton(
          context,
          isLoading: likeLoading,
          isActive: isLiked,
          activeIcon: Icons.favorite,
          inactiveIcon: Icons.favorite_border,
          activeLabel: 'Liked',
          inactiveLabel: 'Like',
          activeColor: AppColors.error,
          onPressed: onToggleLike,
        ),
        const SizedBox(height: 12),
        _buildFullWidthButton(
          context,
          isLoading: false,
          isActive: false,
          activeIcon: Icons.playlist_add,
          inactiveIcon: Icons.playlist_add,
          activeLabel: 'Add to List',
          inactiveLabel: 'Add to List',
          activeColor: AppColors.primary,
          onPressed: onAddToList,
        ),
      ],
    );
  }

  Widget _buildOutlinedButton(
    BuildContext context, {
    required bool isLoading,
    required bool isActive,
    required IconData activeIcon,
    required IconData inactiveIcon,
    required String activeLabel,
    required String inactiveLabel,
    required VoidCallback onPressed,
  }) {
    return OutlinedButton.icon(
      onPressed: isLoading ? null : onPressed,
      icon: isLoading
          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
          : Icon(
              isActive ? activeIcon : inactiveIcon,
              color: isActive ? AppColors.primary : AppColors.textSecondaryFor(context),
            ),
      label: Text(
        isActive ? activeLabel : inactiveLabel,
        style: TextStyle(
          color: isActive ? AppColors.primary : AppColors.textSecondaryFor(context),
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 14),
        side: BorderSide(color: isActive ? AppColors.primary : AppColors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildFullWidthButton(
    BuildContext context, {
    required bool isLoading,
    required bool isActive,
    required IconData activeIcon,
    required IconData inactiveIcon,
    required String activeLabel,
    required String inactiveLabel,
    required Color activeColor,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading
            ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
            : Icon(
                isActive ? activeIcon : inactiveIcon,
                color: isActive ? activeColor : AppColors.textSecondaryFor(context),
              ),
        label: Text(
          isActive ? activeLabel : inactiveLabel,
          style: TextStyle(
            color: isActive ? activeColor : AppColors.textSecondaryFor(context),
          ),
        ),
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          side: BorderSide(color: isActive ? activeColor : AppColors.border),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
