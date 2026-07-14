import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/features/auth/presentation/providers/auth_provider.dart';

class GenreSelectionScreen extends StatefulWidget {
  const GenreSelectionScreen({super.key});

  @override
  State<GenreSelectionScreen> createState() => _GenreSelectionScreenState();
}

class _GenreSelectionScreenState extends State<GenreSelectionScreen> {
  final Set<String> _selectedGenres = {};
  final AuthProvider _provider = AuthProvider();
  bool _isSaving = false;

  static const String _onboardingSeenKey = 'genre_onboarding_seen';

  static const List<Map<String, dynamic>> _genres = [
    {'name': 'Action', 'icon': Icons.local_fire_department},
    {'name': 'Adventure', 'icon': Icons.explore},
    {'name': 'Animation', 'icon': Icons.animation},
    {'name': 'Comedy', 'icon': Icons.sentiment_very_satisfied},
    {'name': 'Crime', 'icon': Icons.gavel},
    {'name': 'Drama', 'icon': Icons.theater_comedy},
    {'name': 'Fantasy', 'icon': Icons.auto_awesome},
    {'name': 'History', 'icon': Icons.history_edu},
    {'name': 'Horror', 'icon': Icons.warning_amber},
    {'name': 'Music', 'icon': Icons.music_note},
    {'name': 'Mystery', 'icon': Icons.search},
    {'name': 'Romance', 'icon': Icons.favorite},
    {'name': 'Science Fiction', 'icon': Icons.rocket_launch},
    {'name': 'TV Movie', 'icon': Icons.tv},
    {'name': 'Thriller', 'icon': Icons.psychology},
    {'name': 'War', 'icon': Icons.security},
    {'name': 'Western', 'icon': Icons.landscape},
    {'name': 'Family', 'icon': Icons.family_restroom},
  ];

  @override
  void initState() {
    super.initState();
    _provider.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  Future<void> _saveGenres() async {
    if (_selectedGenres.isEmpty) return;
    setState(() => _isSaving = true);
    final success = await _provider.updateGenres(_selectedGenres.toList());
    if (success && mounted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_onboardingSeenKey, true);
      context.go('/home');
    } else {
      setState(() => _isSaving = false);
    }
  }

  void _toggleGenre(String genre) {
    setState(() {
      if (_selectedGenres.contains(genre)) {
        _selectedGenres.remove(genre);
      } else {
        _selectedGenres.add(genre);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 40),
            const Icon(
              Icons.movie_creation_rounded,
              size: 60,
              color: AppColors.primary,
            ),
            SizedBox(height: 20),
            Text(
              'What genres do you like?',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: AppColors.textPrimaryFor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Pick at least 3 to personalize your recommendations',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondaryFor(context),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    childAspectRatio: 2.2,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: _genres.length,
                  itemBuilder: (context, index) {
                    final genre = _genres[index];
                    final isSelected = _selectedGenres.contains(genre['name']);
                    return GestureDetector(
                      onTap: () => _toggleGenre(genre['name'] as String),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary.withValues(alpha: 0.2)
                              : AppColors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.border,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              genre['icon'] as IconData,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textSecondaryFor(context),
                              size: 22,
                            ),
                            SizedBox(height: 4),
                            Text(
                              genre['name'] as String,
                              style: TextStyle(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textSecondaryFor(context),
                                fontSize: 12,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selectedGenres.length >= 3 && !_isSaving
                          ? _saveGenres
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        disabledBackgroundColor: Theme.of(context).inputDecorationTheme.fillColor,
                        disabledForegroundColor: AppColors.textHintFor(context),
                      ),
                      child: _isSaving
                          ? SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              _selectedGenres.isEmpty
                                  ? 'Select at least 3 genres'
                                  : _selectedGenres.length < 3
                                      ? '${3 - _selectedGenres.length} more to go'
                                      : 'Continue',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _isSaving ? null : () async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool(_onboardingSeenKey, true);
                      if (mounted) context.go('/home');
                    },
                    child: Text(
                      'Skip for now',
                      style: TextStyle(color: AppColors.textSecondaryFor(context)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
