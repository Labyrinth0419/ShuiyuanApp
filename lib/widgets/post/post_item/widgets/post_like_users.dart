import 'package:flutter/material.dart';

import '../../../../l10n/s.dart';
import '../../../../models/topic.dart';
import '../../../../plugins/plugin_manifest.dart';
import '../../../../plugins/script_labels.dart';
import '../../../../services/discourse/discourse_service.dart';
import '../../../../utils/platform_utils.dart';
import '../../../common/smart_avatar.dart';
import '../../../user/user_card.dart';

/// 点开楼层的点赞数字才请求名单；折叠时释放分页状态。
class PostLikeUsers extends StatefulWidget {
  const PostLikeUsers({super.key, required this.postId});

  final int postId;

  @override
  State<PostLikeUsers> createState() => _PostLikeUsersState();
}

class _PostLikeUsersState extends State<PostLikeUsers> {
  final _users = <ReactionUser>[];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final result = await DiscourseService().getPostLikeUsers(
        widget.postId,
        page: _page,
      );
      if (!mounted) return;
      setState(() {
        _users.addAll(result.users);
        _page++;
        _hasMore = result.hasMore;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.25),
        ),
      ),
      child: ScriptLabels(
        hook: PluginHook.likedUserLabel,
        rows: [
          for (final user in _users) {'username': user.username},
        ],
        builder: (labels) => Wrap(
          spacing: 4,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Icon(
                Icons.favorite_rounded,
                size: 14,
                color: Colors.pinkAccent.withValues(alpha: 0.85),
              ),
            ),
            for (final (i, user) in _users.indexed)
              _buildUserAvatar(user, labels.elementAtOrNull(i) ?? ''),
            if (_loading)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                child: SizedBox.square(
                  dimension: 14,
                  child: CircularProgressIndicator(strokeWidth: 1.8),
                ),
              )
            else if (_failed || _hasMore)
              Material(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.55),
                shape: const StadiumBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _load,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Text(
                      _failed ? context.l10n.common_retry : '更多',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              )
            else if (_users.isEmpty)
              Text(
                '暂无点赞人',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserAvatar(ReactionUser user, String label) {
    return Builder(
      builder: (avatarContext) {
        Widget item = Material(
          color: Colors.transparent,
          shape: const StadiumBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () {
              final box = avatarContext.findRenderObject() as RenderBox;
              showUserCard(
                context: avatarContext,
                anchorRect: box.localToGlobal(Offset.zero) & box.size,
                username: user.username,
                nameFallback: user.name,
                avatarFallbackUrl: user.getAvatarUrl(size: 144),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SmartAvatar(
                    radius: 12,
                    imageUrl: user.avatarTemplate.isEmpty
                        ? null
                        : user.getAvatarUrl(size: 48),
                    fallbackText: user.username,
                  ),
                  if (label.isNotEmpty)
                    Flexible(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          label,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
        if (PlatformUtils.isDesktop) {
          item = Tooltip(message: user.username, child: item);
        }
        return Semantics(button: true, label: user.username, child: item);
      },
    );
  }
}
