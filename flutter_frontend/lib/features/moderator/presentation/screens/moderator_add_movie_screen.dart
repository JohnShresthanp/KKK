import 'package:flutter/material.dart';
import 'package:flutter_frontend/features/admin/presentation/providers/moderator_provider.dart';
import 'package:flutter_frontend/features/admin/presentation/widgets/movie_form.dart';

class ModeratorAddMovieScreen extends StatefulWidget {
  const ModeratorAddMovieScreen({super.key});

  @override
  State<ModeratorAddMovieScreen> createState() => _ModeratorAddMovieScreenState();
}

class _ModeratorAddMovieScreenState extends State<ModeratorAddMovieScreen> {
  final ModeratorProvider _provider = ModeratorProvider();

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
