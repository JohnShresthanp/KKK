import 'package:flutter/material.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/widgets/primary_button.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/moderator_provider.dart';

class ReportReviewSheet extends StatefulWidget {
  final String reviewId;
  final ModeratorProvider moderatorProvider;
  final VoidCallback? onReportSubmitted;

  const ReportReviewSheet({
    super.key,
    required this.reviewId,
    required this.moderatorProvider,
    this.onReportSubmitted,
  });

  @override
  State<ReportReviewSheet> createState() => _ReportReviewSheetState();
}

class _ReportReviewSheetState extends State<ReportReviewSheet> {
  String? _selectedReason;
  final TextEditingController _descriptionController = TextEditingController();
  bool _isSubmitting = false;

  static const List<Map<String, String>> _reasons = [
    {'value': 'Spam', 'label': 'Spam'},
    {'value': 'Harassment', 'label': 'Harassment'},
    {'value': 'Hate Speech', 'label': 'Hate Speech'},
    {'value': 'Offensive Language', 'label': 'Offensive Language'},
    {'value': 'Spoiler without Warning', 'label': 'Spoiler without Warning'},
    {'value': 'False Information', 'label': 'False Information'},
    {'value': 'Duplicate', 'label': 'Duplicate'},
    {'value': 'Other', 'label': 'Other'},
  ];

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitReport() async {
    if (_selectedReason == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a reason')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final success = await widget.moderatorProvider.submitReviewReport(
        widget.reviewId,
        _selectedReason!,
        description: _descriptionController.text.isNotEmpty
            ? _descriptionController.text
            : null,
      );

      if (!mounted) return;

      if (success) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Thank you. Your report has been submitted.'),
            backgroundColor: AppColors.success,
          ),
        );
        widget.onReportSubmitted?.call();
      } else {
        final errorMsg = _extractErrorMessage();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg), backgroundColor: AppColors.error),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to submit report.'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String _extractErrorMessage() {
    final error = widget.moderatorProvider.error;
    if (error != null && error.contains('already reported')) {
      return 'You have already reported this review.';
    }
    return error ?? 'Unable to submit report.';
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        24 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.flag_outlined, color: AppColors.error, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Report Review',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Help us understand why you\'re reporting this review.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 16),
          ..._reasons.map((reason) => _buildReasonTile(reason)),
          const SizedBox(height: 16),
          TextField(
            controller: _descriptionController,
            maxLines: 3,
            maxLength: 500,
            decoration: const InputDecoration(
              hintText: 'Additional details (optional)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Cancel'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  text: 'Submit Report',
                  isLoading: _isSubmitting,
                  onPressed: _isSubmitting ? null : _submitReport,
                  backgroundColor: AppColors.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReasonTile(Map<String, String> reason) {
    final isSelected = _selectedReason == reason['value'];
    return GestureDetector(
      onTap: () {
        setState(() => _selectedReason = reason['value']);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.error.withValues(alpha: 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.error : AppColors.border,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
              color: isSelected ? AppColors.error : AppColors.textSecondary,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                reason['label']!,
                style: TextStyle(
                  color: isSelected ? AppColors.error : AppColors.textPrimary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
