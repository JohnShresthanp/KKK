import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/widgets/primary_button.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/admin_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/confirmation_dialog.dart';
import 'package:flutter_frontend/shared/models/admin_models.dart';

class AdminReviewsScreen extends StatefulWidget {
  const AdminReviewsScreen({super.key});

  @override
  State<AdminReviewsScreen> createState() => _AdminReviewsScreenState();
}

class _AdminReviewsScreenState extends State<AdminReviewsScreen> {
  final AdminProvider _provider = AdminProvider();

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

  Future<void> _approveReview(String reviewId) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Approve Review',
      message: 'This will remove the flag and approve the review.',
      confirmText: 'Approve',
      confirmColor: AppColors.success,
    );
    if (confirmed) await _provider.approveReview(reviewId);
  }

  Future<void> _dismissFlag(String reviewId) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Dismiss Flag',
      message: 'This will dismiss the flag without approving the review.',
      confirmText: 'Dismiss',
    );
    if (confirmed) await _provider.dismissFlag(reviewId);
  }

  Future<void> _deleteReview(String reviewId) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Delete Review',
      message: 'This will permanently delete the review. This cannot be undone.',
      confirmText: 'Delete',
    );
    if (confirmed) await _provider.deleteReview(reviewId);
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
                    itemBuilder: (context, index) => _buildReviewCard(_provider.flaggedReviews[index]),
                  ),
                ),
    );
  }

  Widget _buildReviewCard(FlaggedReviewModel review) {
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
              if (review.movieTitle.isNotEmpty)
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
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
          ),
          if (review.flagNote != null && review.flagNote!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, size: 14, color: AppColors.textHintFor(context)),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      review.flagNote!,
                      style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: 8),
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.surfaceFor(context),
                backgroundImage: review.reviewerAvatar != null && review.reviewerAvatar!.isNotEmpty
                    ? CachedNetworkImageProvider(review.reviewerAvatar!)
                    : null,
                child: review.reviewerAvatar == null || review.reviewerAvatar!.isEmpty
                    ? Icon(Icons.person, size: 12, color: AppColors.textSecondaryFor(context))
                    : null,
              ),
              SizedBox(width: 6),
              GestureDetector(
                onTap: () => context.push('/profile/${review.reviewerName}'),
                child: Text(
                  review.reviewerName,
                  style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 12),
                ),
              ),
              Spacer(),
              if (review.flaggedByName != null)
                Text(
                  'Flagged by ${review.flaggedByName}',
                  style: TextStyle(color: AppColors.textHintFor(context), fontSize: 11),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  text: 'Approve',
                  onPressed: () => _approveReview(review.reviewId),
                  backgroundColor: AppColors.success,
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _dismissFlag(review.reviewId),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textSecondaryFor(context),
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Dismiss'),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => _deleteReview(review.reviewId),
                icon: const Icon(Icons.delete_outline, color: AppColors.error, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
