import 'package:flutter/material.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/widgets/app_textfield.dart';
import 'package:flutter_frontend/core/widgets/primary_button.dart';

class MovieForm extends StatefulWidget {
  final Map<String, dynamic>? initialData;
  final Future<bool> Function(Map<String, dynamic> data) onSubmit;
  final String submitText;

  const MovieForm({
    super.key,
    this.initialData,
    required this.onSubmit,
    this.submitText = 'Save Movie',
  });

  @override
  State<MovieForm> createState() => _MovieFormState();
}

class _MovieFormState extends State<MovieForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _originalTitleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _releaseDateController;
  late final TextEditingController _runtimeController;
  late final TextEditingController _languageController;
  late final TextEditingController _directorController;
  late final TextEditingController _castController;
  late final TextEditingController _trailerUrlController;
  late final TextEditingController _posterUrlController;
  late final TextEditingController _backdropUrlController;
  String _status = 'Released';
  List<String> _selectedGenres = [];
  bool _isSubmitting = false;

  static const List<String> _allGenres = [
    'Action', 'Adventure', 'Animation', 'Comedy', 'Crime', 'Drama',
    'Fantasy', 'History', 'Horror', 'Music', 'Mystery', 'Romance',
    'Science Fiction', 'TV Movie', 'Thriller', 'War', 'Western', 'Family',
  ];

  static const List<String> _statuses = [
    'Rumored', 'Planned', 'In Production', 'Post Production', 'Released', 'Canceled',
  ];

  @override
  void initState() {
    super.initState();
    final d = widget.initialData ?? {};
    _titleController = TextEditingController(text: d['title'] as String? ?? '');
    _originalTitleController = TextEditingController(text: d['originalTitle'] as String? ?? '');
    _descriptionController = TextEditingController(text: d['description'] as String? ?? d['overview'] as String? ?? '');
    _releaseDateController = TextEditingController(text: d['releaseDate'] as String? ?? '');
    _runtimeController = TextEditingController(text: d['runtime']?.toString() ?? '');
    _languageController = TextEditingController(text: d['language'] as String? ?? '');
    _directorController = TextEditingController(text: d['director'] as String? ?? '');
    _castController = TextEditingController(text: d['cast'] as String? ?? '');
    _trailerUrlController = TextEditingController(text: d['trailerUrl'] as String? ?? '');
    _posterUrlController = TextEditingController(text: d['posterUrl'] as String? ?? '');
    _backdropUrlController = TextEditingController(text: d['backdropUrl'] as String? ?? '');
    _status = d['status'] as String? ?? 'Released';
    _selectedGenres = (d['genres'] as List<dynamic>?)?.cast<String>() ?? [];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _originalTitleController.dispose();
    _descriptionController.dispose();
    _releaseDateController.dispose();
    _runtimeController.dispose();
    _languageController.dispose();
    _directorController.dispose();
    _castController.dispose();
    _trailerUrlController.dispose();
    _posterUrlController.dispose();
    _backdropUrlController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSubmitting = true);

    final data = <String, dynamic>{
      'title': _titleController.text.trim(),
      'originalTitle': _originalTitleController.text.trim(),
      'description': _descriptionController.text.trim(),
      'releaseDate': _releaseDateController.text.trim(),
      'runtime': int.tryParse(_runtimeController.text.trim()),
      'language': _languageController.text.trim(),
      'director': _directorController.text.trim(),
      'cast': _castController.text.trim(),
      'trailerUrl': _trailerUrlController.text.trim(),
      'posterUrl': _posterUrlController.text.trim(),
      'backdropUrl': _backdropUrlController.text.trim(),
      'status': _status,
      'genres': _selectedGenres,
    };

    final success = await widget.onSubmit(data);
    if (mounted) {
      setState(() => _isSubmitting = false);
      if (success) Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              controller: _titleController,
              hintText: 'Movie Title *',
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _originalTitleController,
              hintText: 'Original Title',
            ),
            SizedBox(height: 14),
            AppTextField(
              controller: _posterUrlController,
              hintText: 'Poster URL',
              prefixIcon: Icon(Icons.image_outlined, color: AppColors.textHintFor(context), size: 20),
            ),
            SizedBox(height: 14),
            AppTextField(
              controller: _backdropUrlController,
              hintText: 'Backdrop URL',
              prefixIcon: Icon(Icons.landscape_outlined, color: AppColors.textHintFor(context), size: 20),
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _descriptionController,
              hintText: 'Description',
              maxLines: 4,
            ),
            SizedBox(height: 14),
            AppTextField(
              controller: _releaseDateController,
              hintText: 'Release Date (YYYY-MM-DD)',
              keyboardType: TextInputType.datetime,
              prefixIcon: Icon(Icons.calendar_today, color: AppColors.textHintFor(context), size: 20),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _runtimeController,
                    hintText: 'Runtime (min)',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    controller: _languageController,
                    hintText: 'Language',
                  ),
                ),
              ],
            ),
            SizedBox(height: 14),
            AppTextField(
              controller: _directorController,
              hintText: 'Director',
              prefixIcon: Icon(Icons.person_outline, color: AppColors.textHintFor(context), size: 20),
            ),
            SizedBox(height: 14),
            AppTextField(
              controller: _castController,
              hintText: 'Cast (comma separated)',
              prefixIcon: Icon(Icons.group_outlined, color: AppColors.textHintFor(context), size: 20),
            ),
            SizedBox(height: 14),
            AppTextField(
              controller: _trailerUrlController,
              hintText: 'Trailer URL',
              prefixIcon: Icon(Icons.play_circle_outline, color: AppColors.textHintFor(context), size: 20),
            ),
            SizedBox(height: 18),
            Text('Status', style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 13)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: AppColors.inputFill,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButton<String>(
                value: _status,
                isExpanded: true,
                dropdownColor: AppColors.surface,
                underline: SizedBox(),
                style: TextStyle(color: AppColors.textPrimaryFor(context)),
                items: _statuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                onChanged: (v) => setState(() => _status = v ?? _status),
              ),
            ),
            SizedBox(height: 18),
            Text('Genres', style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _allGenres.map((genre) {
                final isSelected = _selectedGenres.contains(genre);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedGenres.remove(genre);
                      } else {
                        _selectedGenres.add(genre);
                      }
                    });
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.primary.withValues(alpha: 0.15)
                          : AppColors.inputFill,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Text(
                      genre,
                      style: TextStyle(
                        color: isSelected ? AppColors.primary : AppColors.textSecondaryFor(context),
                        fontSize: 13,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            PrimaryButton(
              text: _isSubmitting ? 'Saving...' : widget.submitText,
              onPressed: _isSubmitting ? null : _submit,
              isLoading: _isSubmitting,
            ),
          ],
        ),
      ),
    );
  }
}
