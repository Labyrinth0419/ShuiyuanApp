import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/models/topic.dart';

void main() {
  test('多种贴表情独立计数，撤回只针对自己且遵循站点时限', () {
    final post = Post.fromJson({
      'id': 42,
      'can_retort': true,
      'retorts': [
        {
          'emoji': 'wave',
          'usernames': ['a', 'b'],
        },
        {
          'emoji': 'heart',
          'usernames': ['b'],
        },
      ],
      'my_retorts': [
        {'emoji': 'wave', 'updated_at': '2026-03-01T10:00:00Z'},
      ],
    });
    final own = post.retorts.first;
    final before = DateTime.utc(2026, 3, 1, 10, 0, 29);
    expect((own.count, own.mine, own.canToggleAt(before, 30)), (2, true, true));
    expect(own.canToggleAt(before.add(const Duration(seconds: 2)), 30), false);
    expect(post.retorts.last.mine, false);
    expect(post.nativeLike.count, 0);
    expect(post.copyWith().retorts, post.retorts);
    expect(post.copyWith(retorts: []), isNot(post));
    expect(Post.fromJson({'id': 42}).canRetort, false);
  });

  test('点赞只读取动作 2；使用服务器返回的状态、计数和撤回权限', () {
    final post = Post.fromJson({
      'id': 42,
      'actions_summary': [
        {'id': 3, 'count': 9, 'acted': true},
        {'id': 2, 'count': 1, 'can_act': true},
      ],
    });
    expect(post.nativeLike, (count: 1, acted: false, canToggle: true));
    final liked = post.withActionsSummary([
      {'id': 2, 'count': 2, 'acted': true, 'can_undo': true},
    ]);
    expect(liked.nativeLike, (count: 2, acted: true, canToggle: true));
    final locked = liked.withActionsSummary([
      {'id': 2, 'count': 2, 'acted': true},
    ]);
    expect(locked.nativeLike.canToggle, isFalse);
    expect(locked, isNot(liked));
    expect(locked.copyWith().likeCount, 2);
    expect(locked.withActionsSummary([]).nativeLike, (
      count: 0,
      acted: false,
      canToggle: false,
    ));
  });
}
