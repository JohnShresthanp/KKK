import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../theme/profile_theme.dart';

class MoviePosterCard extends StatelessWidget {
  final String? posterUrl;
  final bool isPlaceholder;
  final VoidCallback? onTap;

  const MoviePosterCard({
    super.key,
    this.posterUrl,
    this.isPlaceholder = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Hero(
        tag: posterUrl ?? 'placeholder_${DateTime.now().millisecondsSinceEpoch}',
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          width: 140,
          height: 210,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(ProfileTheme.borderRadius),
            color: ProfileTheme.secondarySurface(context),
          ),
          child: isPlaceholder
              ? _buildPlaceholder(context)
              : _buildPoster(context),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.1);
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(ProfileTheme.borderRadius),
        color: ProfileTheme.secondarySurface(context),
        border: Border.all(
          color: ProfileTheme.divider(context),
          width: 1,
        ),
      ),
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          color: ProfileTheme.greyText(context),
          size: 40,
        ),
      ),
    );
  }

  Widget _buildPoster(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(ProfileTheme.borderRadius),
      child: CachedNetworkImage(
        imageUrl: posterUrl ?? '',
        fit: BoxFit.cover,
        placeholder: (_, _) => Container(
          color: ProfileTheme.secondarySurface(context),
          child: const Center(
            child: CircularProgressIndicator(
              color: ProfileTheme.accentGold,
              strokeWidth: 2,
            ),
          ),
        ),
        errorWidget: (_, _, _) => _buildPlaceholder(context),
      ),
    );
  }
}
