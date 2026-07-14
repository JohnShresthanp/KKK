import 'package:flutter/material.dart';
import 'package:flutter_frontend/core/theme/colors.dart';
import 'package:flutter_frontend/core/utils/error_handler.dart';
import 'package:flutter_frontend/core/widgets/error_widget.dart';
import 'package:flutter_frontend/features/lists/data/repository/list_repository_impl.dart';
import 'package:flutter_frontend/shared/models/list_model.dart';

class AddToListSheet extends StatefulWidget {
  final String movieId;
  final ScrollController? scrollController;

  const AddToListSheet({super.key, required this.movieId, this.scrollController});

  @override
  State<AddToListSheet> createState() => _AddToListSheetState();
}

class _AddToListSheetState extends State<AddToListSheet> {
  final ListRepositoryImpl _repository = ListRepositoryImpl();
  List<ListModel> _lists = [];
  bool _isLoading = true;
  String? _error;
  Set<String> _adding = {};
  Set<String> _added = {};
  bool _creatingList = false;

  @override
  void initState() {
    super.initState();
    _loadLists();
  }

  Future<void> _loadLists() async {
    setState(() => _isLoading = true);
    try {
      final allLists = await _repository.getLists();
      _lists = allLists.where((l) => !l.isSystem).toList();
    } catch (e) {
      _error = extractErrorMessage(e);
    }
    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _addTo(String listId) async {
    setState(() => _adding.add(listId));
    try {
      await _repository.addMovieToList(listId, widget.movieId);
      if (!mounted) return;
      setState(() {
        _adding.remove(listId);
        _added.add(listId);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _adding.remove(listId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(extractErrorMessage(e)), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _createListAndAdd(String name) async {
    setState(() => _creatingList = true);
    try {
      final newList = await _repository.createList(name, null, false);
      await _repository.addMovieToList(newList.id, widget.movieId);
      if (!mounted) return;
      setState(() {
        _creatingList = false;
        _lists.insert(0, newList);
        _added.add(newList.id);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _creatingList = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(extractErrorMessage(e)), backgroundColor: AppColors.error),
      );
    }
  }

  void _showCreateListDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text('Create New List', style: TextStyle(color: AppColors.textPrimary)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: const InputDecoration(
            hintText: 'List name',
            hintStyle: TextStyle(color: AppColors.textHint),
          ),
          textCapitalization: TextCapitalization.sentences,
          onSubmitted: (value) {
            if (value.trim().isNotEmpty) {
              Navigator.pop(ctx);
              _createListAndAdd(value.trim());
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(ctx);
                _createListAndAdd(controller.text.trim());
              }
            },
            child: const Text('Create', style: TextStyle(color: AppColors.primary)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add to List',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: AppColors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: AppErrorWidget(message: _error!, onRetry: _loadLists),
            )
          else
            Expanded(
              child: ListView.separated(
                controller: widget.scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: _lists.length + 1,
                separatorBuilder: (_, __) => const Divider(height: 1, color: AppColors.border),
                itemBuilder: (context, index) {
                  if (index == _lists.length) {
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: _creatingList
                          ? const Text(
                              'Creating...',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            )
                          : const Text(
                              'Create new list',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                      onTap: _creatingList ? null : _showCreateListDialog,
                    );
                  }
                  final list = _lists[index];
                  final isAdding = _adding.contains(list.id);
                  final isAdded = _added.contains(list.id);
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isAdded
                            ? AppColors.primary.withOpacity(0.25)
                            : AppColors.primary.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        isAdded ? Icons.check : Icons.list,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      list.name,
                      style: TextStyle(
                        color: isAdded ? AppColors.primary : AppColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      '${list.movieCount} movies',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    trailing: isAdding
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                          )
                        : isAdded
                            ? const Icon(Icons.check_circle, color: AppColors.primary)
                            : const Icon(Icons.add_circle_outline, color: AppColors.textSecondary),
                    onTap: isAdding || isAdded ? null : () => _addTo(list.id),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
