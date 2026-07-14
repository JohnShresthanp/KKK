import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/utils/helpers.dart';

class MovieBackdrop extends StatelessWidget {
  final String? backdropPath;
  final String title;
  final VoidCallback onBack;

  const MovieBackdrop({
    super.key,
    required this.backdropPath,
    required this.title,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            CachedNetworkImage(
              imageUrl: getImageUrl(backdropPath, size: 'original'),
              fit: BoxFit.cover,
              placeholder: (_, _) => Container(color: AppColors.shimmerBase),
              errorWidget: (_, _, _) => Container(
                color: AppColors.shimmerBase,
                child: Icon(Icons.movie, size: 64, color: AppColors.textHintFor(context)),
              ),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.0, 0.7, 1.0],
                  colors: [Colors.transparent, Colors.transparent, AppColors.background],
                ),
              ),
            ),
          ],
        ),
      ),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: onBack,
      ),
    );
  }
}
