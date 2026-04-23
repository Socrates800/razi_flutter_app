import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/post_model.dart';
import '../providers/category_provider.dart';
import '../providers/post_provider.dart';
import '../theme/app_theme.dart';
import 'add_edit_post_screen.dart';

class PostDetailScreen extends StatelessWidget {
  final int postId;

  const PostDetailScreen({super.key, required this.postId});

  Future<void> _deletePost(BuildContext context, Post post) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Post'),
        content: const Text('Are you sure you want to delete this post?'),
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

    await context.read<PostProvider>().deletePost(post.id!);
    if (!context.mounted) return;

    Navigator.pop(context, 'deleted');
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Post deleted')));
  }

  Future<void> _sharePost(Post post) async {
    final shareText = '${post.title}\n\n${post.content}';
    final hasImage = post.imagePath != null && post.imagePath!.isNotEmpty;

    if (hasImage) {
      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          files: [XFile(post.imagePath!)],
          subject: post.title,
        ),
      );
    } else {
      await SharePlus.instance.share(
        ShareParams(text: shareText, subject: post.title),
      );
    }
  }

  Future<void> _openEdit(BuildContext context, Post post) async {
    final result = await Navigator.push<String>(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            AddEditPostScreen(post: post),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slide = Tween<Offset>(
            begin: const Offset(0.07, 0),
            end: Offset.zero,
          ).animate(animation);
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
    if (result == null || !context.mounted) return;

    if (result == 'updated') {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Post updated')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Post?>(
      future: context.read<PostProvider>().getPostById(postId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final post = snapshot.data;
        if (post == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Post Detail')),
            body: const Center(child: Text('Post not found')),
          );
        }

        final hasImage = post.imagePath != null && post.imagePath!.isNotEmpty;
        final category = context.watch<CategoryProvider>().findById(
          post.categoryId,
        );
        final colorScheme = Theme.of(context).colorScheme;
        final gradients = Theme.of(context).extension<AppGradients>()!;

        return Scaffold(
          extendBodyBehindAppBar: true,
          appBar: AppBar(title: const Text('Post')),
          floatingActionButtonLocation:
              FloatingActionButtonLocation.centerFloat,
          floatingActionButton: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              color: Theme.of(context).cardColor.withValues(alpha: 0.9),
              boxShadow: [
                BoxShadow(
                  color: colorScheme.shadow.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Wrap(
              spacing: 10,
              children: [
                FloatingActionButton.small(
                  heroTag: 'edit-post-${post.id}',
                  onPressed: () => _openEdit(context, post),
                  child: const Icon(Icons.edit_outlined),
                ),
                FloatingActionButton.small(
                  heroTag: 'share-post-${post.id}',
                  onPressed: () => _sharePost(post),
                  child: const Icon(Icons.share_outlined),
                ),
                FloatingActionButton.small(
                  heroTag: 'delete-post-${post.id}',
                  backgroundColor: colorScheme.errorContainer,
                  foregroundColor: colorScheme.onErrorContainer,
                  onPressed: () => _deletePost(context, post),
                  child: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
          body: Container(
            decoration: BoxDecoration(gradient: gradients.background),
            child: ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 96, 18, 90),
              children: [
                Text(
                  post.title,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 14,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatDate(post.createdAt),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                if (category != null) const SizedBox(height: 12),
                if (category != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      gradient: LinearGradient(
                        colors: [
                          Color(category.color).withValues(alpha: 0.28),
                          Color(category.color).withValues(alpha: 0.1),
                        ],
                      ),
                      border: Border.all(
                        color: Color(category.color).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: Color(category.color),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 7),
                        Text(
                          category.name,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 16),
                if (hasImage)
                  Hero(
                    tag: 'post-image-${post.id}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Image.file(
                        File(post.imagePath!),
                        fit: BoxFit.cover,
                        height: 260,
                        width: double.infinity,
                      ),
                    ),
                  ),
                if (hasImage) const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Theme.of(context).cardColor.withValues(alpha: 0.72),
                  ),
                  child: Text(
                    post.content,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      height: 1.78,
                      letterSpacing: 0.12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month/${local.year} $hour:$minute';
  }
}
