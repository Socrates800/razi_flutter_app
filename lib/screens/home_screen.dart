import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/category_provider.dart';
import '../models/post_model.dart';
import '../providers/post_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/post_card.dart';
import '../widgets/search_bar.dart';
import 'add_edit_post_screen.dart';
import 'category_management_screen.dart';
import 'post_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final Set<int> _selectedIds = {};
  final Set<int> _removingIds = {};
  late final AnimationController _fabController;

  bool get _isSelectionMode => _selectedIds.isNotEmpty;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _fabController.dispose();
    super.dispose();
  }

  void _toggleSelection(int postId) {
    setState(() {
      if (_selectedIds.contains(postId)) {
        _selectedIds.remove(postId);
      } else {
        _selectedIds.add(postId);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedIds.clear();
    });
  }

  Future<void> _openAddEdit({Post? post}) async {
    final result = await Navigator.push<String>(
      context,
      _buildRoute(builder: (_) => AddEditPostScreen(post: post)),
    );

    if (!mounted || result == null) return;

    if (result == 'created') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Post created')));
    } else if (result == 'updated') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Post updated')));
    }
  }

  Future<void> _openPost(Post post) async {
    if (_isSelectionMode) {
      _toggleSelection(post.id!);
      return;
    }

    final result = await Navigator.push<String>(
      context,
      _buildRoute(builder: (_) => PostDetailScreen(postId: post.id!)),
    );

    if (!mounted || result == null) return;
    if (result == 'deleted') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Post deleted')));
    }
  }

  Future<void> _confirmDeleteSelected() async {
    final provider = context.read<PostProvider>();
    final selectedCount = _selectedIds.length;
    if (selectedCount == 0) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Selected Posts'),
        content: Text('Delete $selectedCount selected post(s)?'),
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

    if (confirmed != true) return;

    setState(() {
      _removingIds.addAll(_selectedIds);
    });
    await Future<void>.delayed(const Duration(milliseconds: 230));

    await provider.deleteMultiplePosts(_selectedIds.toList());
    setState(() {
      _removingIds.clear();
    });
    _clearSelection();

    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$selectedCount post(s) deleted')));
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<PostProvider, CategoryProvider>(
      builder: (context, provider, categoryProvider, _) {
        final posts = provider.filteredPosts;
        final categories = categoryProvider.categories;
        final gradients = Theme.of(context).extension<AppGradients>()!;
        final colorScheme = Theme.of(context).colorScheme;

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(
            title: _isSelectionMode
                ? Text('${_selectedIds.length} selected')
                : const Text('Stories'),
            leading: _isSelectionMode
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: _clearSelection,
                  )
                : null,
            actions: [
              if (!_isSelectionMode)
                IconButton(
                  tooltip: 'Manage categories',
                  onPressed: () {
                    Navigator.push(
                      context,
                      _buildRoute(
                        builder: (_) => const CategoryManagementScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.category_outlined),
                ),
              if (_isSelectionMode)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: _confirmDeleteSelected,
                  tooltip: 'Delete selected',
                ),
            ],
          ),
          floatingActionButton: _isSelectionMode
              ? null
              : ScaleTransition(
                  scale: Tween<double>(begin: 1, end: 1.06).animate(
                    CurvedAnimation(
                      parent: _fabController,
                      curve: Curves.easeInOut,
                    ),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      gradient: gradients.primaryButton,
                      boxShadow: [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: 0.35),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: FloatingActionButton(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      onPressed: () => _openAddEdit(),
                      child: const Icon(Icons.add),
                    ),
                  ),
                ),
          body: Container(
            decoration: BoxDecoration(gradient: gradients.background),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: Column(
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: gradients.heroHeader,
                        boxShadow: [
                          BoxShadow(
                            color: colorScheme.primary.withValues(alpha: 0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Daily Stories',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${posts.length} posts available',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.84),
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    BlogSearchBar(
                      initialValue: provider.currentQuery,
                      onChanged: (query) {
                        provider.searchPosts(query);

                        final matches = provider.filteredPosts;
                        if (query.trim().isNotEmpty &&
                            matches.length == 1 &&
                            !_isSelectionMode) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _openPost(matches.first);
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 56,
                      child: ListView(
                        clipBehavior: Clip.none,
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        children: [
                          _CategoryChip(
                            label: 'All',
                            color: colorScheme.primary,
                            isSelected:
                                provider.selectedCategoryId == null &&
                                !provider.showUncategorizedOnly,
                            onTap: provider.clearCategoryFilter,
                          ),
                          _CategoryChip(
                            label: 'Uncategorized',
                            color: colorScheme.secondary,
                            isSelected: provider.showUncategorizedOnly,
                            onTap: provider.filterUncategorized,
                          ),
                          ...categories.map((category) {
                            return _CategoryChip(
                              label: category.name,
                              color: Color(category.color),
                              isSelected:
                                  provider.selectedCategoryId == category.id,
                              onTap: () =>
                                  provider.filterByCategory(category.id),
                            );
                          }),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          final offset = Tween<Offset>(
                            begin: const Offset(0.05, 0),
                            end: Offset.zero,
                          ).animate(animation);
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: offset,
                              child: child,
                            ),
                          );
                        },
                        child: posts.isEmpty
                            ? _EmptyState(
                                key: ValueKey(
                                  'empty-${provider.currentQuery}-${provider.selectedCategoryId}',
                                ),
                                hasQuery:
                                    provider.currentQuery.isNotEmpty ||
                                    provider.selectedCategoryId != null ||
                                    provider.showUncategorizedOnly,
                              )
                            : ListView.builder(
                                key: ValueKey(
                                  'list-${provider.currentQuery}-${provider.selectedCategoryId}',
                                ),
                                physics: const BouncingScrollPhysics(),
                                itemCount: posts.length,
                                itemBuilder: (context, index) {
                                  final post = posts[index];
                                  final category = categoryProvider.findById(
                                    post.categoryId,
                                  );
                                  final isSelected = _selectedIds.contains(
                                    post.id,
                                  );
                                  final isRemoving = _removingIds.contains(
                                    post.id,
                                  );

                                  return TweenAnimationBuilder<double>(
                                    key: ValueKey(post.id),
                                    tween: Tween<double>(begin: 0, end: 1),
                                    duration: Duration(
                                      milliseconds: 340 + (index * 55),
                                    ),
                                    curve: Curves.easeOutCubic,
                                    builder: (context, value, child) {
                                      return Transform.translate(
                                        offset: Offset(0, 18 * (1 - value)),
                                        child: Opacity(
                                          opacity: value,
                                          child: child,
                                        ),
                                      );
                                    },
                                    child: PostCard(
                                      post: post,
                                      categoryName: category?.name,
                                      categoryColor: category?.color,
                                      showCheckbox: _isSelectionMode,
                                      isSelected: isSelected,
                                      isRemoving: isRemoving,
                                      onSelectChanged: (_) =>
                                          _toggleSelection(post.id!),
                                      onLongPress: () =>
                                          _toggleSelection(post.id!),
                                      onTap: () => _openPost(post),
                                    ),
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  PageRouteBuilder<T> _buildRoute<T>({required WidgetBuilder builder}) {
    return PageRouteBuilder<T>(
      pageBuilder: (context, animation, secondaryAnimation) => builder(context),
      transitionDuration: const Duration(milliseconds: 360),
      reverseTransitionDuration: const Duration(milliseconds: 280),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final fade = CurvedAnimation(parent: animation, curve: Curves.easeOut);
        final slide =
            Tween<Offset>(
              begin: const Offset(0.08, 0.02),
              end: Offset.zero,
            ).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            );

        return FadeTransition(
          opacity: fade,
          child: SlideTransition(position: slide, child: child),
        );
      },
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isSelected;
  final VoidCallback onTap;

  const _CategoryChip({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(30),
            gradient: isSelected
                ? LinearGradient(colors: [color, color.withValues(alpha: 0.75)])
                : null,
            color: isSelected
                ? null
                : Theme.of(context).colorScheme.surface.withValues(alpha: 0.82),
            border: Border.all(
              color: isSelected
                  ? Colors.transparent
                  : Theme.of(
                      context,
                    ).colorScheme.outlineVariant.withValues(alpha: 0.65),
            ),
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: isSelected ? 0.35 : 0.14),
                blurRadius: isSelected ? 16 : 8,
                spreadRadius: isSelected ? 0.6 : 0,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isSelected
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final bool hasQuery;

  const _EmptyState({required this.hasQuery, super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.auto_stories_rounded,
            size: 66,
            color: colorScheme.primary.withValues(alpha: 0.8),
          ),
          const SizedBox(height: 12),
          Text(
            hasQuery ? 'No posts found' : 'No posts yet',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            hasQuery
                ? 'Try another search keyword.'
                : 'Tap + to create your first blog post.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
