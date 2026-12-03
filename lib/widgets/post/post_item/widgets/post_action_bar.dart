import 'package:flutter/material.dart';
import 'package:app_icons/app_icons.dart';
import '../../../../l10n/s.dart';
import '../../../../models/topic.dart';
import '../../../../services/preloaded_data_service.dart';
import '../../../../utils/platform_utils.dart';

/// 帖子底部操作栏
class PostActionBar extends StatelessWidget {
  final Post post;
  final bool isGuest;
  final bool isOwnPost;
  final bool isLiking;
  final NativePostLike like;
  final bool canRetort;
  final VoidCallback? onPickRetort;
  final List<Post> replies;
  final ValueNotifier<bool> isLoadingRepliesNotifier;
  final ValueNotifier<bool> showRepliesNotifier;
  final VoidCallback onToggleLike;
  final VoidCallback onToggleLikeUsers;
  final VoidCallback? onReply;
  final VoidCallback onShowMoreMenu;
  final VoidCallback onToggleReplies;
  final bool hideRepliesButton;
  final VoidCallback? onAddBoost;
  final bool canBoost;
  final bool hasBoosts;

  /// 操作栏左侧插槽(post-voting 问答话题的赞成/反对控件)
  final Widget? leadingSlot;

  /// post-voting(问答)话题:官方语义——答案帖无回复按钮(评论代替
  /// 追问),答案帖默认无点赞(post_voting_enable_likes_on_answers);
  /// 问题帖回复按钮语义变「回答」。
  final bool isPostVotingTopic;

  const PostActionBar({
    super.key,
    required this.post,
    required this.isGuest,
    required this.isOwnPost,
    required this.isLiking,
    required this.like,
    required this.canRetort,
    required this.onPickRetort,
    required this.replies,
    required this.isLoadingRepliesNotifier,
    required this.showRepliesNotifier,
    required this.onToggleLike,
    required this.onToggleLikeUsers,
    this.onReply,
    required this.onShowMoreMenu,
    required this.onToggleReplies,
    this.hideRepliesButton = false,
    this.onAddBoost,
    this.canBoost = false,
    this.hasBoosts = false,
    this.leadingSlot,
    this.isPostVotingTopic = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final leftButton = (post.replyCount > 0 && !hideRepliesButton)
        ? _buildRepliesButton(theme)
        : null;
    final rightActions = _buildRightActions(context, theme);

    // 右侧整组放进 Wrap：放得下时单行右对齐，放不下时自动换行，
    // 不做宽度估算，由布局系统自己决定
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (leadingSlot != null) ...[leadingSlot!, const SizedBox(width: 8)],
        if (leftButton != null) ...[leftButton, const SizedBox(width: 12)],
        Expanded(
          child: Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: rightActions,
          ),
        ),
      ],
    );
  }

  Widget _buildRepliesButton(ThemeData theme) {
    return ValueListenableBuilder<bool>(
      valueListenable: isLoadingRepliesNotifier,
      builder: (context, isLoadingReplies, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: showRepliesNotifier,
          builder: (context, showReplies, _) {
            return GestureDetector(
              onTap: isLoadingReplies ? null : onToggleReplies,
              child: Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: showReplies
                      ? theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.3,
                        )
                      : theme.colorScheme.surfaceContainerHighest.withValues(
                          alpha: 0.3,
                        ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: showReplies
                        ? theme.colorScheme.primary.withValues(alpha: 0.2)
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isLoadingReplies && replies.isEmpty)
                      const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else ...[
                      Icon(
                        Symbols.chat_bubble_rounded,
                        size: 15,
                        color: showReplies
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${post.replyCount}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: showReplies
                              ? theme.colorScheme.primary
                              : theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        showReplies
                            ? Symbols.keyboard_arrow_up_rounded
                            : Symbols.keyboard_arrow_down_rounded,
                        size: 18,
                        color: showReplies
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Widget> _buildRightActions(BuildContext context, ThemeData theme) {
    final actions = <Widget>[];
    // 问答话题官方语义:答案帖(非首帖)隐藏点赞与回复(评论代替追问);
    // 问题帖保留点赞,回复语义变「回答」。likes 开关按站点设置
    // post_voting_enable_likes_on_answers(缺省 false)。
    final isPvAnswer = isPostVotingTopic && post.postNumber != 1;
    final pvLikesOnAnswers =
        PreloadedDataService()
            .siteSettingsSync?['post_voting_enable_likes_on_answers'] ==
        true;
    if (!isGuest) {
      if (canRetort) {
        actions.add(
          IconButton(
            tooltip: '贴表情',
            icon: const Icon(Icons.add_reaction_outlined, size: 20),
            onPressed: onPickRetort,
          ),
        );
      }
      final hideLike = isPvAnswer && !pvLikesOnAnswers;
      if (!hideLike && (like.canToggle || like.acted || like.count > 0)) {
        final filled = like.acted || isOwnPost;
        actions.add(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (like.count > 0)
                Tooltip(
                  message: '查看点赞人',
                  child: TextButton(
                    onPressed: onToggleLikeUsers,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(40, 40),
                    ),
                    child: Text('${like.count}'),
                  ),
                ),
              IconButton(
                tooltip: isOwnPost
                    ? '不能给自己点赞'
                    : like.acted
                    ? (like.canToggle ? '取消点赞' : '已点赞')
                    : '点赞',
                icon: Icon(
                  filled
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: like.acted ? Colors.pinkAccent : null,
                  size: 22,
                ),
                onPressed: !isOwnPost && like.canToggle && !isLiking
                    ? onToggleLike
                    : null,
              ),
            ],
          ),
        );
      }
      if (!isOwnPost && canBoost && !hasBoosts) {
        actions.add(
          _iconCircle(
            theme,
            tooltip: 'Boost',
            icon: Symbols.rocket_launch_rounded,
            onTap: onAddBoost,
          ),
        );
      }
      if (!isPvAnswer) {
        actions.add(
          _iconCircle(
            theme,
            tooltip: isPostVotingTopic
                ? S.current.postVoting_answer
                : context.l10n.common_reply,
            icon: Symbols.reply_rounded,
            onTap: onReply,
          ),
        );
      }
    }
    actions.add(
      _iconCircle(
        theme,
        icon: Symbols.more_horiz_rounded,
        onTap: onShowMoreMenu,
      ),
    );
    return actions;
  }

  Widget _iconCircle(
    ThemeData theme, {
    String? tooltip,
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    Widget child = GestureDetector(
      onTap: onTap,
      child: Container(
        height: 36,
        width: 36,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.3,
          ),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
      ),
    );
    // Tooltip(OverlayPortal + 手势 + MouseRegion)单个构建 ~0.8ms,
    // 且触摸端长按气泡几乎不可达(这些按钮是即时 tap 动作),只在
    // 桌面端保留(hover 提示有真实价值)。楼层挂载路径上每省一点
    // 都直接改善滚动帧预算。
    if (tooltip != null && PlatformUtils.isDesktop) {
      child = Tooltip(message: tooltip, child: child);
    }
    return child;
  }
}
