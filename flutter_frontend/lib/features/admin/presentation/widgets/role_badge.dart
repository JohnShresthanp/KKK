import 'package:flutter/material.dart';
import 'package:flutter_frontend/core/theme/colors.dart';

class RoleBadge extends StatelessWidget {
  final String role;

  RoleBadge({super.key, required this.role});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (role) {
      'super_admin' || 'admin' => ('Admin', AppColors.primary),
      'moderator' => ('Moderator', AppColors.warning),
      _ => ('User', AppColors.textSecondaryFor(context)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
