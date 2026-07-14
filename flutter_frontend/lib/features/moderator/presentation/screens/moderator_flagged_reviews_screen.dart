import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/moderator_provider.dart';
import 'package:flutter_frontend/shared/models/admin_models.dart';

class ModeratorFlaggedReviewsScreen extends StatefulWidget {
  const ModeratorFlaggedReviewsScreen({super.key});

  @override
  State<ModeratorFlaggedReviewsScreen> createState() => _ModeratorFlaggedReviewsScreenState();
}

class _ModeratorFlaggedReviewsScreenState extends State<ModeratorFlaggedReviewsScreen> {
  final ModeratorProvider _provider = ModeratorProvider();

  @override
  void initState() {
    super.initState();
    _provider.addListener(_onProviderUpdate);
    _provider.loadFlaggedReviews();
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
    return Scaffold(
      appBar: AppBar(title: const Text('Flagged Reviews')),
      body: _provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _provider.flaggedReviews.isEmpty
              ? Center(
                  child: Text('No flagged reviews', style: TextStyle(color: AppColors.textSecondaryFor(context))),
                )
              : RefreshIndicator(
                  onRefresh: _provider.loadFlaggedReviews,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _provider.flaggedReviews.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _buildCard(_provider.flaggedReviews[index]),
                  ),
                ),
    );
  }

  Widget _buildCard(FlaggedReviewModel review) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: () => context.push('/movies/${review.movieId}'),
                child: Text(
                  review.movieTitle,
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  review.flagReason,
                  style: const TextStyle(color: AppColors.error, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            review.reviewContent,
            style: TextStyle(color: AppColors.textPrimaryFor(context), fontSize: 14),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 8),
          Text(
            'By ${review.reviewerName}',
            style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
