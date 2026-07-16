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
    _provider.loadReviewReports();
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

  Future<void> _updateStatus(String reportId, String status) async {
    await _provider.updateReportStatus(reportId, status);
  }

  Future<void> _deleteReviewFromReport(String reportId) async {
    final confirmed = await ConfirmationDialog.show(
      context: context,
      title: 'Delete Review',
      message: 'This will permanently delete the review and mark the report as resolved.',
      confirmText: 'Delete',
    );
    if (confirmed) {
      await _provider.deleteReviewFromReport(reportId);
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

  void _showDetailDialog(ReviewReportModel report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => _ReportDetailSheet(
        report: report,
        onWarnUser: () {
          Navigator.pop(ctx);
          _warnUser(report.reviewerId.toString());
        },
        onBanUser: () {
          Navigator.pop(ctx);
          _banUser(report.reviewerId.toString(), report.reviewerName);
        },
        onUpdateStatus: (status) async {
          await _updateStatus(report.reportId, status);
          if (mounted) Navigator.pop(ctx);
        },
        onDeleteReview: () async {
          Navigator.pop(ctx);
          await _deleteReviewFromReport(report.reportId);
        },
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'PENDING':
        return AppColors.warning;
      case 'REVIEWED':
        return AppColors.primary;
      case 'DISMISSED':
        return AppColors.textHint;
      case 'ACTION_TAKEN':
        return AppColors.success;
      default:
        return AppColors.textHint;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reported Reviews')),
      body: _provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _provider.reviewReports.isEmpty
              ? Center(
                  child: Text('No reported reviews', style: TextStyle(color: AppColors.textSecondaryFor(context))),
                )
              : RefreshIndicator(
                  onRefresh: _provider.loadReviewReports,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _provider.reviewReports.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) => _buildReportCard(_provider.reviewReports[index]),
                  ),
                ),
    );
  }

  Widget _buildReportCard(ReviewReportModel report) {
    return GestureDetector(
      onTap: () => _showDetailDialog(report),
      child: Container(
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
                _buildStatusBadge(report.status),
                const SizedBox(width: 8),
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
            const SizedBox(height: 8),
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
                const Spacer(),
                Text(
                  'Reported by ${report.reporterName}',
                  style: TextStyle(color: AppColors.textHintFor(context), fontSize: 11),
                ),
              ],
            ),
            if (report.reportedAt != null) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.schedule, size: 12, color: AppColors.textHint),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(report.reportedAt),
                    style: TextStyle(color: AppColors.textHintFor(context), fontSize: 11),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: PrimaryButton(
                    text: 'Keep',
                    onPressed: () => _updateStatus(report.reportId, 'DISMISSED'),
                    backgroundColor: AppColors.success,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: PrimaryButton(
                    text: 'Delete',
                    onPressed: () => _deleteReviewFromReport(report.reportId),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _statusColor(status).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _statusColor(status),
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _ReportDetailSheet extends StatelessWidget {
  final ReviewReportModel report;
  final VoidCallback onWarnUser;
  final VoidCallback onBanUser;
  final ValueChanged<String> onUpdateStatus;
  final VoidCallback onDeleteReview;

  const _ReportDetailSheet({
    required this.report,
    required this.onWarnUser,
    required this.onBanUser,
    required this.onUpdateStatus,
    required this.onDeleteReview,
  });

  Color _statusColor(String status) {
    switch (status) {
      case 'PENDING':
        return AppColors.warning;
      case 'REVIEWED':
        return AppColors.primary;
      case 'DISMISSED':
        return AppColors.textHint;
      case 'ACTION_TAKEN':
        return AppColors.success;
      default:
        return AppColors.textHint;
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '';
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Report Details',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              Row(
                children: [
                  _buildStatusBadge(report.status),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            report.movieTitle,
            style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 16),
          const Text(
            'Full Review',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              report.reviewContent,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 14, height: 1.4),
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Review Author', report.reviewerName),
          _buildInfoRow('Reported by', report.reporterName),
          _buildInfoRow('Reason', report.reportReason),
          if (report.reportedAt != null)
            _buildInfoRow('Date', _formatDate(report.reportedAt)),
          const Divider(color: AppColors.border, height: 24),
          const Text(
            'Actions',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  text: 'Dismiss',
                  onPressed: () => onUpdateStatus('DISMISSED'),
                  backgroundColor: AppColors.textHint,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  text: 'Reviewed',
                  onPressed: () => onUpdateStatus('REVIEWED'),
                  backgroundColor: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: PrimaryButton(
                  text: 'Take Action',
                  onPressed: () => onUpdateStatus('ACTION_TAKEN'),
                  backgroundColor: AppColors.warning,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: PrimaryButton(
                  text: 'Delete Review',
                  onPressed: onDeleteReview,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onWarnUser,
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
                  onPressed: onBanUser,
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
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.textHint, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: AppColors.textPrimary, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _statusColor(status).withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: _statusColor(status),
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
