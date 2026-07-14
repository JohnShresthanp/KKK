import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/profile_theme.dart';

class ProfileTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;

  const ProfileTabs({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
  });

  static const List<String> _tabs = ['Profile', 'Diary', 'Lists', 'Watchlist'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: List.generate(_tabs.length, (index) {
            return Expanded(
              child: GestureDetector(
                onTap: () => onTabChanged(index),
                child: _buildTab(
                  context,
                  _tabs[index],
                  selectedIndex == index,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Container(
          height: 1,
          color: ProfileTheme.divider(context),
        ),
      ],
    );
  }

  Widget _buildTab(BuildContext context, String label, bool isSelected) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? ProfileTheme.primaryText(context) : ProfileTheme.greyText(context),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 2,
          width: double.infinity,
          decoration: BoxDecoration(
            color: isSelected ? ProfileTheme.accentGold : Colors.transparent,
            borderRadius: BorderRadius.circular(1),
          ),
        ),
      ],
    );
  }

}
