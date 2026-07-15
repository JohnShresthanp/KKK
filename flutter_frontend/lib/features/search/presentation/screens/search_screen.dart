import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/utils/error_handler.dart';
import 'package:flutter_frontend/core/widgets/loading_indicator.dart';
import 'package:flutter_frontend/core/widgets/error_widget.dart';
import 'package:flutter_frontend/features/search/data/repository/search_repository_impl.dart';
import 'package:flutter_frontend/features/search/presentation/widgets/search_result_card.dart';
import 'package:flutter_frontend/shared/models/movie_model.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final SearchRepositoryImpl _repository = SearchRepositoryImpl();
  List<MovieModel> _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  String? _error;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) return;
    setState(() {
      _isLoading = true;
      _hasSearched = true;
      _error = null;
    });

    try {
      final results = await _repository.searchMovies(query.trim());
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _error = extractErrorMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
          decoration: InputDecoration(
            hintText: 'Search movies, people...',
            hintStyle: TextStyle(color: AppColors.textHintFor(context)),
            border: InputBorder.none,
            suffixIcon: IconButton(
              icon: const Icon(Icons.search),
              onPressed: () => _search(_searchController.text),
            ),
          ),
          onSubmitted: _search,
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return LoadingIndicator();
    }

    if (_error != null) {
      return AppErrorWidget(
        message: _error!,
        onRetry: () => _search(_searchController.text),
      );
    }

    if (!_hasSearched) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 80, color: AppColors.textHintFor(context)),
            SizedBox(height: 16),
            Text(
              'Search for your favorite movies',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: AppColors.textSecondaryFor(context)),
            ),
          ],
        ),
      );
    }

    if (_results.isEmpty) {
      return Center(
        child: Text('No results found', style: TextStyle(color: AppColors.textSecondaryFor(context))),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _search(_searchController.text),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _results.length,
        itemBuilder: (context, index) {
          return SearchResultCard(
            movie: _results[index],
            onTap: () => context.push('/movies/${_results[index].id}'),
          );
        },
      ),
    );
  }
}
