import 'package:flutter/material.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/admin_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/movie_form.dart';

class AdminAddMovieScreen extends StatefulWidget {
  const AdminAddMovieScreen({super.key});

  @override
  State<AdminAddMovieScreen> createState() => _AdminAddMovieScreenState();
}

class _AdminAddMovieScreenState extends State<AdminAddMovieScreen> {
  final AdminProvider _provider = AdminProvider();

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Movie')),
      body: MovieForm(
        submitText: 'Add Movie',
        onSubmit: (data) async {
          return await _provider.addMovie(data);
        },
      ),
    );
  }
}
