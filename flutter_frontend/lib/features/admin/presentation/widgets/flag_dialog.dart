import 'package:flutter/material.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/widgets/primary_button.dart';

class FlagDialog extends StatefulWidget {
  final String reviewId;
  final Future<bool> Function(String reviewId, String reason, {String? note}) onFlag;

  const FlagDialog({
    super.key,
    required this.reviewId,
    required this.onFlag,
  });

  static Future<bool?> show({
    required BuildContext context,
    required String reviewId,
    required Future<bool> Function(String reviewId, String reason, {String? note}) onFlag,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => FlagDialog(reviewId: reviewId, onFlag: onFlag),
    );
  }

  @override
  State<FlagDialog> createState() => _FlagDialogState();
}

class _FlagDialogState extends State<FlagDialog> {
  String _selectedReason = 'Spam';
  final _noteController = TextEditingController();
  bool _isSubmitting = false;

  static const List<String> _reasons = [
    'Spam',
    'Abuse',
    'Offensive',
    'Fake Review',
    'Copyright',
    'Other',
  ];

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _isSubmitting = true);
    final success = await widget.onFlag(
      widget.reviewId,
      _selectedReason,
      note: _noteController.text.isNotEmpty ? _noteController.text : null,
    );
    if (mounted) {
      Navigator.of(context).pop(success);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surfaceFor(context),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text('Flag Review', style: TextStyle(color: AppColors.textPrimaryFor(context))),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reason', style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 13)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: DropdownButton<String>(
              value: _selectedReason,
              isExpanded: true,
              dropdownColor: AppColors.surface,
              underline: SizedBox(),
              style: TextStyle(color: AppColors.textPrimaryFor(context)),
              items: _reasons.map((r) => DropdownMenuItem(value: r, child: Text(r))).toList(),
              onChanged: (v) => setState(() => _selectedReason = v ?? _selectedReason),
            ),
          ),
          SizedBox(height: 14),
          Text('Note (optional)', style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 13)),
          SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 3,
            style: TextStyle(color: AppColors.textPrimaryFor(context)),
            decoration: InputDecoration(
              hintText: 'Add a note...',
              hintStyle: TextStyle(color: AppColors.textHintFor(context)),
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text('Cancel', style: TextStyle(color: AppColors.textSecondaryFor(context))),
        ),
        SizedBox(
          width: 100,
          child: PrimaryButton(
            text: 'Flag',
            onPressed: _isSubmitting ? null : _submit,
            isLoading: _isSubmitting,
            backgroundColor: AppColors.error,
          ),
        ),
      ],
    );
  }
}
