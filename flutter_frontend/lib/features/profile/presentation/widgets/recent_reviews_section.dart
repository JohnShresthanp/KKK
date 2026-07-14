import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/profile_models.dart';
import '../theme/profile_theme.dart';
import 'review_card.dart';

class RecentReviewsSection extends StatelessWidget {
  final List<ProfileMovie> reviews;
  final List<ProfileMovie> allReviews;
  final VoidCallback? onViewAll;

  const RecentReviewsSection({
    super.key,
    required this.reviews,
    this.allReviews = const [],
    this.onViewAll,
  });

  void _showAllReviews(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: ProfileTheme.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ProfileTheme.greyText,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'ALL REVIEWS',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ProfileTheme.primaryText,
                      letterSpacing: 1.5,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: ProfileTheme.greyText,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: allReviews.isEmpty
                  ? Center(
                      child: Text(
                        'No reviews yet',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: ProfileTheme.greyText,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: scrollController,
                      itemCount: allReviews.length,
                      itemBuilder: (context, index) {
                        return ReviewCard(movie: allReviews[index]);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ProfileTheme.pagePadding,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'RECENT REVIEWS',
                style: ProfileTheme.sectionTitle,
              ),
              GestureDetector(
                onTap: () => _showAllReviews(context),
                child: Text(
                  'ALL',
                  style: ProfileTheme.greenText,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (reviews.isEmpty)
          _buildEmptyState()
        else
          ...reviews.map((review) => ReviewCard(movie: review)),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.rate_review_outlined,
              color: ProfileTheme.greyText,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              'No reviews yet',
              style: GoogleFonts.inter(
                fontSize: 14,
                color: ProfileTheme.greyText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
