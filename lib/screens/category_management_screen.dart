import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/category_model.dart';
import '../providers/category_provider.dart';
import '../providers/post_provider.dart';

class CategoryManagementScreen extends StatelessWidget {
  const CategoryManagementScreen({super.key});

  Future<void> _openCategoryDialog(
    BuildContext context, {
    Category? category,
  }) async {
    final nameController = TextEditingController(text: category?.name ?? '');
    var selectedHsv = HSVColor.fromColor(Color(category?.color ?? 0xFF8B6F47));
    final formKey = GlobalKey<FormState>();

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(category == null ? 'Add Category' : 'Edit Category'),
              content: Form(
                key: formKey,
                child: SizedBox(
                  width: 420,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: 'Category name',
                          prefixIcon: Icon(Icons.label_outline_rounded),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Category name is required';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _HsvPicker(
                        hsvColor: selectedHsv,
                        onChanged: (next) =>
                            setDialogState(() => selectedHsv = next),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (!formKey.currentState!.validate()) return;
                    Navigator.pop(context, true);
                  },
                  child: Text(category == null ? 'Create' : 'Update'),
                ),
              ],
            );
          },
        );
      },
    );

    if (shouldSave != true || !context.mounted) return;
    final provider = context.read<CategoryProvider>();
    try {
      if (category == null) {
        await provider.addCategory(
          name: nameController.text,
          color: selectedHsv.toColor().toARGB32(),
        );
      } else {
        await provider.updateCategory(
          category.copyWith(
            name: nameController.text.trim(),
            color: selectedHsv.toColor().toARGB32(),
          ),
        );
      }
      if (!context.mounted) return;
      context.read<PostProvider>().fetchPosts();
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Category name already exists')),
      );
    }
  }

  Future<void> _deleteCategory(BuildContext context, Category category) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text(
          'Delete "${category.name}"? Related posts will become uncategorized.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete != true || !context.mounted) return;
    await context.read<CategoryProvider>().deleteCategory(category.id!);
    if (!context.mounted) return;
    final postProvider = context.read<PostProvider>();
    if (postProvider.selectedCategoryId == category.id) {
      postProvider.clearCategoryFilter();
    }
    await postProvider.fetchPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (context, provider, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Manage Categories')),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _openCategoryDialog(context),
            child: const Icon(Icons.add),
          ),
          body: provider.categories.isEmpty
              ? const Center(
                  child: Text(
                    'No categories yet. Tap + to add your first category.',
                  ),
                )
              : ReorderableListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 90),
                  itemCount: provider.categories.length,
                  onReorder: provider.reorderCategories,
                  itemBuilder: (context, index) {
                    final category = provider.categories[index];
                    final color = Color(category.color);
                    return TweenAnimationBuilder<double>(
                      key: ValueKey(category.id),
                      duration: Duration(milliseconds: 220 + (index * 70)),
                      curve: Curves.easeOutCubic,
                      tween: Tween<double>(begin: 0, end: 1),
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.scale(
                            scale: 0.96 + (0.04 * value),
                            child: child,
                          ),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerLow
                              .withValues(alpha: 0.78),
                          gradient: LinearGradient(
                            colors: [
                              color.withValues(alpha: 0.22),
                              color.withValues(alpha: 0.06),
                            ],
                          ),
                          border: Border.all(
                            color: Theme.of(
                              context,
                            ).colorScheme.outlineVariant.withValues(alpha: 0.5),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.2),
                              blurRadius: 14,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 6,
                              height: 44,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: color,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                category.name,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ),
                            Icon(
                              Icons.drag_indicator_rounded,
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurfaceVariant,
                            ),
                            IconButton(
                              tooltip: 'Edit',
                              onPressed: () => _openCategoryDialog(
                                context,
                                category: category,
                              ),
                              icon: const Icon(Icons.edit_outlined),
                            ),
                            IconButton(
                              tooltip: 'Delete',
                              onPressed: () =>
                                  _deleteCategory(context, category),
                              icon: const Icon(Icons.delete_outline_rounded),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }
}

class _HsvPicker extends StatelessWidget {
  final HSVColor hsvColor;
  final ValueChanged<HSVColor> onChanged;

  const _HsvPicker({required this.hsvColor, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final previewColor = hsvColor.toColor();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            color: previewColor,
            boxShadow: [
              BoxShadow(
                color: previewColor.withValues(alpha: 0.45),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            '#${previewColor.toARGB32().toRadixString(16).toUpperCase()}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Text('Hue', style: Theme.of(context).textTheme.bodyMedium),
        Slider(
          value: hsvColor.hue,
          min: 0,
          max: 360,
          onChanged: (value) => onChanged(hsvColor.withHue(value)),
        ),
        Text('Saturation', style: Theme.of(context).textTheme.bodyMedium),
        Slider(
          value: hsvColor.saturation,
          min: 0,
          max: 1,
          onChanged: (value) => onChanged(hsvColor.withSaturation(value)),
        ),
        Text('Brightness', style: Theme.of(context).textTheme.bodyMedium),
        Slider(
          value: hsvColor.value,
          min: 0,
          max: 1,
          onChanged: (value) => onChanged(hsvColor.withValue(value)),
        ),
      ],
    );
  }
}
