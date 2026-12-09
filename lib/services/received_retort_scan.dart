import 'dart:collection';

import 'package:dio/dio.dart';

import '../models/topic.dart';
import '../models/user_action.dart';

/// 一次只读取一页本人发言；失败保留本页游标，不重复统计已读到的楼层。
class ReceivedRetortScan {
  ReceivedRetortScan({required this.userId, required this.username});

  static const pageSize = 30;
  final int userId;
  final String username;
  final _pending = Queue<UserAction>();
  final _seen = <int>{};
  final _counts = <String, int>{};
  var _offset = 0;
  var _reachedEnd = false;

  int countedPosts = 0;
  int skippedPosts = 0;
  bool get hasMore => !_reachedEnd || _pending.isNotEmpty;
  List<MapEntry<String, int>> get counts =>
      _counts.entries.toList()..sort((a, b) {
        final count = b.value.compareTo(a.value);
        return count != 0 ? count : a.key.compareTo(b.key);
      });

  Future<void> scanNext({
    required Future<UserActionResponse> Function(int offset) fetchActions,
    required Future<Post> Function(int id) fetchPost,
    required bool Function() isCurrent,
  }) async {
    if (!isCurrent() || !hasMore) return;
    if (_pending.isEmpty) {
      final page = await fetchActions(_offset);
      if (!isCurrent()) return;
      _pending.addAll(page.actions.take(pageSize));
      _offset += _pending.length;
      _reachedEnd = _pending.length < pageSize;
    }
    while (_pending.isNotEmpty && isCurrent()) {
      final action = _pending.first;
      final id = action.postId;
      if (id == null || id <= 0) {
        skippedPosts++;
      } else if (!_seen.contains(id)) {
        Post? post;
        try {
          post = await fetchPost(id);
        } on DioException catch (e) {
          if (e.response?.statusCode != 404) rethrow;
        }
        if (!isCurrent()) return;
        _seen.add(id);
        if (post == null ||
            post.id != id ||
            post.userId != userId ||
            post.hidden ||
            post.isDeleted ||
            post.postType != 1) {
          skippedPosts++;
        } else {
          countedPosts++;
          for (final retort in post.retorts) {
            // 同一个人可以对不同楼层贴同一个表情；只排除自己和同组重复项。
            final others =
                retort.usernames.map((name) => name.toLowerCase()).toSet()
                  ..remove(username.toLowerCase());
            if (others.isEmpty) continue;
            _counts.update(
              retort.emoji,
              (n) => n + others.length,
              ifAbsent: () => others.length,
            );
          }
        }
      }
      _pending.removeFirst();
    }
  }
}
