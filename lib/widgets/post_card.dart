import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/post_model.dart';
import '../theme/app_theme.dart';

class PostCard extends StatefulWidget {
  final Post post;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final bool showCheckbox;
  final bool isSelected;
  final bool isRemoving;
  final String? categoryName;
  final int? categoryColor;
  final ValueChanged<bool?>? onSelectChanged;

  const PostCard({
    super.key,
    required this.post,
    required this.onTap,
    required this.onLongPress,
    this.showCheckbox = false,
    this.isSelected = false,
    this.isRemoving = false,
    this.categoryName,
    this.categoryColor,
    this.onSelectChanged,
  });

  @override
  State<PostCard> createState() => _PostCardState();
}

class _PostCardState extends State<PostCard> {
  bool _isPressed = false;
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final post = widget.post;
    final hasImage = post.imagePath != null && post.imagePath!.isNotEmpty;
    final subtitle = post.content.length > 130
        ? '${post.content.substring(0, 130)}...'
        : post.content;
    final colorScheme = Theme.of(context).colorScheme;
    final gradients = Theme.of(context).extension<AppGradients>()!;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 210),
      opacity: widget.isRemoving ? 0 : 1,
      child: AnimatedSize(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
        child: widget.isRemoving
            ? const SizedBox.shrink()
            : Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: AnimatedScale(
                  duration: const Duration(milliseconds: 130),
                  scale: _isPressed ? 0.985 : 1,
                  child: MouseRegion(
                    onEnter: (_) => setState(() => _isHovered = true),
                    onExit: (_) => setState(() => _isHovered = false),
                    child: GestureDetector(
                      onTapDown: (_) => setState(() => _isPressed = true),
                      onTapCancel: () => setState(() => _isPressed = false),
                      onTapUp: (_) => setState(() => _isPressed = false),
                      onTap: widget.onTap,
                      onLongPress: widget.onLongPress,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(22),
                          gradient: gradients.cardStroke,
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withValues(
                                alpha: _isHovered ? 0.20 : 0.1,
                              ),
                              blurRadius: _isHovered ? 26 : 16,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                            child: Container(
                              color: widget.isSelected
                                  ? colorScheme.primaryContainer.withValues(
                                      alpha: 0.58,
                                    )
                                  : Theme.of(context).brightness ==
                                        Brightness.dark
                                  ? colorScheme.surfaceContainerHigh.withValues(
                                      alpha: 0.72,
                                    )
                                  : colorScheme.surface.withValues(alpha: 0.78),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (widget.showCheckbox)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 30),
                                        child: Checkbox(
                                          value: widget.isSelected,
                                          onChanged: widget.onSelectChanged,
                                        ),
                                      )
                                    else
                                      _PostThumbnail(
                                        post: post,
                                        hasImage: hasImage,
                                      ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            post.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleMedium
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w700,
                                                ),
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            subtitle,
                                            maxLines: 3,
                                            overflow: TextOverflow.fade,
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodyMedium
                                                ?.copyWith(
                                                  height: 1.35,
                                                  color: colorScheme
                                                      .onSurfaceVariant,
                                                ),
                                          ),
                                          const SizedBox(height: 10),
                                          Row(
                                            children: [
                                              if (widget.categoryName !=
                                                  null) ...[
                                                Container(
                                                  width: 8,
                                                  height: 8,
                                                  decoration: BoxDecoration(
                                                    color: Color(
                                                      widget.categoryColor ??
                                                          0xFF64748B,
                                                    ),
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                                const SizedBox(width: 5),
                                                Flexible(
                                                  child: Text(
                                                    widget.categoryName!,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .bodySmall
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          color: Color(
                                                            widget.categoryColor ??
                                                                0xFF64748B,
                                                          ),
                                                        ),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                              ],
                                              Icon(
                                                Icons.schedule_rounded,
                                                size: 14,
                                                color: colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                              const SizedBox(width: 5),
                                              Text(
                                                _formatDate(post.createdAt),
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: colorScheme
                                                          .onSurfaceVariant,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day/$month ${local.year} $hour:$minute';
  }
}

class _PostThumbnail extends StatelessWidget {
  final Post post;
  final bool hasImage;

  const _PostThumbnail({required this.post, required this.hasImage});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 88,
        height: 88,
        child: hasImage
            ? Hero(
                tag: 'post-image-${post.id}',
                child: Image.file(File(post.imagePath!), fit: BoxFit.cover),
              )
            : Container(
                color: colorScheme.primaryContainer.withValues(alpha: 0.52),
                alignment: Alignment.center,
                child: Icon(Icons.article_rounded, color: colorScheme.primary),
              ),
      ),
    );
  }
}
