import 'package:flutter/material.dart';

import '../../../../l10n/s.dart';
import '../../../../models/topic.dart';
import '../../../../services/discourse/discourse_service.dart';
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Wrap(
          spacing: 4,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final user in _users)
              Builder(
                builder: (avatarContext) => Tooltip(
                  message: user.username,
                  child: IconButton(
                    onPressed: () {
                      final box = avatarContext.findRenderObject() as RenderBox;
                      showUserCard(
                        context: avatarContext,
                        anchorRect: box.localToGlobal(Offset.zero) & box.size,
                        username: user.username,
                        nameFallback: user.name,
                        avatarFallbackUrl: user.getAvatarUrl(size: 144),
                      );
                    },
                    icon: SmartAvatar(
                      radius: 16,
                      imageUrl: user.avatarTemplate.isEmpty
                          ? null
                          : user.getAvatarUrl(size: 64),
                      fallbackText: user.username,
                    ),
                  ),
                ),
              ),
            if (_loading)
              const Padding(
                padding: EdgeInsets.all(8),
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (_failed || _hasMore)
              TextButton(
                onPressed: _load,
                child: Text(_failed ? context.l10n.common_retry : '加载更多'),
              )
            else if (_users.isEmpty)
              const Text('暂无点赞人'),
          ],
        ),
      ),
    );
  }
}
