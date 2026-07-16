import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/utils/helpers.dart';
import 'package:flutter_frontend/features/reviews/presentation/widgets/comments_sheet.dart';
import 'package:flutter_frontend/shared/models/review_model.dart';
import 'package:flutter_frontend/features/reviews/presentation/providers/review_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/moderator_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/flag_dialog.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/report_review_sheet.dart';

class MovieReviewCard extends StatelessWidget {
  final ReviewModel review;
  final ReviewProvider reviewProvider;
  final ModeratorProvider moderatorProvider;
  final String? currentUserId;
  final bool isModerator;
  final String movieId;

  const MovieReviewCard({
    super.key,
    required this.review,
    required this.reviewProvider,
    required this.moderatorProvider,
    this.currentUserId,
    required this.isModerator,
    required this.movieId,
  });

  @override
  Widget build(BuildContext context) {
    final r = review;
    final stars = r.rating;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              GestureDetector(
                onTap: r.username != null ? () => context.push('/profile/${r.username}') : null,
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: r.userAvatar != null && getImageUrl(r.userAvatar, size: 'w100').isNotEmpty
                          ? CachedNetworkImageProvider(getImageUrl(r.userAvatar!, size: 'w100'))
                          : null,
                      child: (r.userAvatar == null || getImageUrl(r.userAvatar, size: 'w100').isEmpty)
                          ? const Icon(Icons.person, size: 16)
                          : null,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      r.username ?? 'Anonymous',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  final filled = star <= stars;
                  final half = !filled && (star - 0.5) <= stars;
                  return Icon(
                    filled ? Icons.star : (half ? Icons.star_half : Icons.star_border),
                    color: AppColors.ratingStar,
                    size: 16,
                  );
                }),
              ),
            ],
          ),
          if (r.content.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              r.content,
              style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 14, height: 1.4),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              GestureDetector(
                onTap: () => reviewProvider.toggleLike(r.id),
                child: Row(
                  children: [
                    Icon(
                      r.isLiked ? Icons.favorite : Icons.favorite_border,
                      color: r.isLiked ? AppColors.error : AppColors.textSecondaryFor(context),
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${r.likeCount}',
                      style: TextStyle(
                        color: r.isLiked ? AppColors.error : AppColors.textSecondaryFor(context),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              GestureDetector(
                onTap: () => showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => CommentsSheet(reviewId: r.id, provider: reviewProvider),
                ),
                child: Row(
                  children: [
                    Icon(Icons.comment_outlined, color: AppColors.textSecondaryFor(context), size: 18),
                    const SizedBox(width: 4),
                    Text(
                      '${r.commentCount}',
                      style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 13),
                    ),
                  ],
                ),
              ),
              if (currentUserId != null && r.userId.toString() == currentUserId) ...[
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.surfaceFor(context),
                        title: const Text('Delete Review'),
                        content: const Text('Are you sure you want to delete this review?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                          TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            child: const Text('Delete', style: TextStyle(color: AppColors.error)),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await reviewProvider.deleteReview(r.id, movieId);
                      reviewProvider.loadMovieReviews(movieId);
                    }
                  },
                  child: const Icon(Icons.delete_outline, color: AppColors.error, size: 18),
                ),
              ],
              if (isModerator) ...[
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () => FlagDialog.show(
                    context: context,
                    reviewId: r.id,
                    onFlag: (reviewId, reason, {note}) async {
                      return await moderatorProvider.flagReview(reviewId, reason, note: note);
                    },
                  ),
                  child: const Icon(Icons.flag_outlined, color: AppColors.warning, size: 18),
                ),
              ] else if (currentUserId != null && r.userId.toString() != currentUserId) ...[
                const SizedBox(width: 16),
                GestureDetector(
                  onTap: () => showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => ReportReviewSheet(
                      reviewId: r.id,
                      moderatorProvider: moderatorProvider,
                    ),
                  ),
                  child: const Icon(Icons.report_outlined, color: AppColors.error, size: 18),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
