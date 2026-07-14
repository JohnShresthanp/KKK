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
  final Set<String> _adding = {};
  final Set<String> _added = {};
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
        backgroundColor: Theme.of(context).dialogBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        contentPadding: const EdgeInsets.all(24.0),
        title: Text(
          'Create New List',
          style: TextStyle(
            color: AppColors.textPrimaryFor(context),
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: TextStyle(color: AppColors.textPrimaryFor(context)),
          decoration: InputDecoration(
            hintText: 'List name',
            hintStyle: TextStyle(color: AppColors.textSecondaryFor(context).withValues(alpha: 0.6)),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            filled: true,
            fillColor: AppColors.inputFillFor(context),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColorsLight.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: AppColorsLight.primary, width: 1.5),
            ),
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
            child: Text('Cancel', style: TextStyle(color: AppColors.textSecondaryFor(context))),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(ctx);
                _createListAndAdd(controller.text.trim());
              }
            },
            child: const Text(
              'Create',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceFor(context),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Add to List',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: Icon(Icons.close, color: AppColors.textSecondaryFor(context)),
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
              child: Material(
                color: Colors.transparent,
                child: ListView.separated(
                  controller: widget.scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  itemCount: _lists.length + 1,
                  separatorBuilder: (_, _) => Divider(height: 1, color: AppColors.borderFor(context)),
                  itemBuilder: (context, index) {
                  if (index == _lists.length) {
                    return ListTile(
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.add,
                          color: AppColors.primary,
                          size: 20,
                        ),
                      ),
                      title: _creatingList
                          ? Text(
                              'Creating...',
                              style: TextStyle(
                                color: AppColors.textSecondaryFor(context),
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
                  final count = list.movieCount;
                  return ListTile(
                    contentPadding: EdgeInsets.symmetric(vertical: 4),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: isAdded
                            ? AppColors.primary.withValues(alpha: 0.25)
                            : AppColors.primary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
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
                        color: isAdded ? AppColors.primary : AppColors.textPrimaryFor(context),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    subtitle: Text(
                      '$count ${count == 1 ? 'movie' : 'movies'}',
                      style: TextStyle(color: AppColors.textSecondaryFor(context), fontSize: 12),
                    ),
                    trailing: isAdding
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                          )
                        : isAdded
                            ? Icon(Icons.check_circle, color: AppColors.primary)
                            : Icon(Icons.add_circle_outline, color: AppColors.textSecondaryFor(context)),
                    onTap: isAdding || isAdded ? null : () => _addTo(list.id),
                  );
                },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
