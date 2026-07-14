import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/utils/error_handler.dart';
import 'package:flutter_frontend/core/utils/helpers.dart';
import 'package:flutter_frontend/core/widgets/loading_indicator.dart';
import 'package:flutter_frontend/core/widgets/error_widget.dart';
import 'package:flutter_frontend/features/feed/data/repository/feed_repository_impl.dart';
import 'package:flutter_frontend/shared/models/list_model.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  State<FeedScreen> createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final FeedRepositoryImpl _repository = FeedRepositoryImpl();
  List<ListModel> _curatedLists = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCurated();
  }

  Future<void> _loadCurated() async {
    _isLoading = true;
    setState(() {});
    try {
      _curatedLists = await _repository.getCuratedLists();
    } catch (e) {
      _error = extractErrorMessage(e);
    }
    _isLoading = false;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Feed', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const LoadingIndicator()
                : _error != null
                    ? AppErrorWidget(message: _error!, onRetry: _loadCurated)
                    : RefreshIndicator(
                        onRefresh: _loadCurated,
                        child: _curatedLists.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.auto_awesome, size: 48, color: AppColors.textHintFor(context)),
                                      SizedBox(height: 16),
                                      Text(
                                        'No curated collections yet',
                                        style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 16),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Check back later for moderator-curated picks',
                                        style: TextStyle(color: AppColors.textHintFor(context), fontSize: 13),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                itemCount: _curatedLists.length,
                                itemBuilder: (context, index) =>
                                    _buildCuratedCard(_curatedLists[index]),
                              ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCuratedCard(ListModel list) {
    final movieCount = list.movies?.length ?? list.movieCount;
    return GestureDetector(
      onTap: () => context.push('/lists/${list.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            list.coverImage != null && list.coverImage!.isNotEmpty
                ? ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                    child: CachedNetworkImage(
                      imageUrl: getImageUrl(list.coverImage!, size: 'w500'),
                      width: double.infinity,
                      height: 160,
                      fit: BoxFit.cover,
                      placeholder: (_, _) => Container(
                        height: 160,
                        color: AppColors.shimmerBase,
                      ),
                      errorWidget: (_, _, _) => _buildPlaceholderCover(),
                    ),
                  )
                : _buildPlaceholderCover(),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.auto_awesome, size: 14, color: AppColors.primary),
                      const SizedBox(width: 6),
                      const Text('CURATED COLLECTION',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                            letterSpacing: 0.5,
                          )),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    list.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  if (list.description != null && list.description!.isNotEmpty) ...[
                    SizedBox(height: 6),
                    Text(
                      list.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 13),
                    ),
                  ],
                  SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.movie, size: 14, color: AppColors.textSecondaryFor(context)),
                      SizedBox(width: 4),
                      Text('$movieCount movies',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondaryFor(context))),
                      SizedBox(width: 16),
                      Icon(Icons.person_outline, size: 14, color: AppColors.textSecondaryFor(context)),
                      SizedBox(width: 4),
                      Text(list.username ?? 'Moderator',
                          style: TextStyle(fontSize: 12, color: AppColors.textSecondaryFor(context))),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Text('Open List',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            )),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholderCover() {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Theme.of(context).colorScheme.primary,
            Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
      ),
      child: Center(
        child: Icon(
          Icons.movie_filter,
          color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.54),
          size: 48,
        ),
      ),
    );
  }
}
