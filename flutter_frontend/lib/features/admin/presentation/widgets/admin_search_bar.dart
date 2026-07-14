import 'package:flutter/material.dart';
import 'package:flutter_frontend/core/theme/colors.dart';

class AdminSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onFilterPressed;

  AdminSearchBar({
    super.key,
    this.controller,
    this.hintText,
    this.onChanged,
    this.onFilterPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            onChanged: onChanged,
            style: TextStyle(color: AppColors.textPrimaryFor(context)),
            decoration: InputDecoration(
              hintText: hintText ?? 'Search...',
              hintStyle: TextStyle(color: AppColors.textHintFor(context)),
              prefixIcon: Icon(Icons.search, color: AppColors.textHintFor(context), size: 20),
              filled: true,
              fillColor: AppColors.inputFill,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: AppColors.border),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
          ),
        ),
        if (onFilterPressed != null) ...[
          SizedBox(width: 10),
          IconButton(
            onPressed: onFilterPressed,
            icon: Icon(Icons.filter_list, color: AppColors.textSecondaryFor(context)),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.inputFill,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.border),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
