import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/widgets/primary_button.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/admin_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/confirmation_dialog.dart';
import 'package:flutter_frontend/shared/models/admin_models.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  final AdminProvider _provider = AdminProvider();

  @override
  void initState() {
    super.initState();
    _provider.addListener(_onProviderUpdate);
    _provider.loadReportedReviews();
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

  Future<void> _keepReview(String reviewId) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Keep Review',
      message: 'This will dismiss all reports for this review.',
      confirmText: 'Keep',
      confirmColor: AppColors.success,
    );
    if (confirmed) await _provider.keepReview(reviewId);
  }

  Future<void> _deleteReview(String reviewId) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Delete Review',
      message: 'This will permanently delete the review. This cannot be undone.',
      confirmText: 'Delete',
    );
    if (confirmed) {
      // TODO: call actual delete review API
    }
  }

  Future<void> _warnUser(String userId) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Warn User',
      message: 'Send a warning to this user?',
      confirmText: 'Send Warning',
      confirmColor: AppColors.warning,
    );
    if (confirmed) await _provider.warnUser(userId.toString());
  }

  Future<void> _banUser(String userId, String username) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Ban User',
      message: 'Are you sure you want to ban $username?',
      confirmText: 'Ban',
    );
    if (confirmed) {
      // TODO: call actual ban user API
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reported Reviews')),
      body: _provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _provider.reportedReviews.isEmpty
              ? Center(
                  child: Text('No reported reviews', style: TextStyle(color: AppColors.textSecondaryFor(context))),
                )
              : RefreshIndicator(
                  onRefresh: _provider.loadReportedReviews,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _provider.reportedReviews.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _buildReportCard(_provider.reportedReviews[index]),
                  ),
                ),
    );
  }

  Widget _buildReportCard(ReviewReportModel report) {
    return Container(
      padding: const EdgeInsets.all(14),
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
                onTap: () => context.push('/movies/${report.movieId}'),
                child: Text(
                  report.movieTitle,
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
                  color: AppColors.warning.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${report.reportCount} report${report.reportCount > 1 ? 's' : ''}',
                  style: const TextStyle(color: AppColors.warning, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          Text(
            report.reviewContent,
            style: TextStyle(color: AppColors.textPrimaryFor(context), fontSize: 14),
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.flag, size: 12, color: AppColors.error),
              const SizedBox(width: 4),
              Text(
                report.reportReason,
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
              Spacer(),
              Text(
                'Reported by ${report.reporterName}',
                style: TextStyle(color: AppColors.textHintFor(context), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  text: 'Keep Review',
                  onPressed: () => _keepReview(report.reviewId),
                  backgroundColor: AppColors.success,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  text: 'Delete',
                  onPressed: () => _deleteReview(report.reviewId),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _warnUser(report.reviewerId.toString()),
                  icon: const Icon(Icons.warning_amber_outlined, size: 16),
                  label: const Text('Warn User'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.warning,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _banUser(report.reviewerId.toString(), report.reviewerName),
                  icon: const Icon(Icons.block, size: 16),
                  label: const Text('Ban User'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: const BorderSide(color: AppColors.border),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
