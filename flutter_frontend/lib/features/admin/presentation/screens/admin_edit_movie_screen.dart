import 'package:flutter/material.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/admin_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/movie_form.dart';

class AdminEditMovieScreen extends StatefulWidget {
  final String movieId;

  const AdminEditMovieScreen({super.key, required this.movieId});

  @override
  State<AdminEditMovieScreen> createState() => _AdminEditMovieScreenState();
}

class _AdminEditMovieScreenState extends State<AdminEditMovieScreen> {
  final AdminProvider _provider = AdminProvider();
  Map<String, dynamic>? _movieData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMovie();
  }

  Future<void> _loadMovie() async {
    // TODO: fetch movie data by widget.movieId
    setState(() {
      _isLoading = false;
      _movieData = {};
    });
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Movie')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : MovieForm(
              initialData: _movieData,
              submitText: 'Update Movie',
              onSubmit: (data) async {
                return await _provider.updateMovie(widget.movieId, data);
              },
            ),
    );
  }
}
