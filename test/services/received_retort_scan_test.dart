import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/models/topic.dart';
import 'package:shuiyuanapp/models/user_action.dart';
import 'package:shuiyuanapp/services/received_retort_scan.dart';

UserAction _action(int id) =>
    UserAction.fromJson({'topic_id': id, 'post_id': id});
Post _post(int id, {int owner = 42}) => Post.fromJson({
  'id': id,
  'username': 'owner',
  'user_id': owner,
  'cooked': '',
  'retorts': [
    {
      'emoji': 'wave',
      'usernames': ['a', 'b', 'OWNER', 'a'],
    },
  ],
});

void main() {
  test('一次只统计 30 条，继续时按偏移取下一页，重复楼层不重计', () async {
    final scan = ReceivedRetortScan(userId: 42, username: 'owner');
    final offsets = <int>[];
    Future<void> run() => scan.scanNext(
      fetchActions: (offset) async {
        offsets.add(offset);
        return UserActionResponse(
          actions: offset == 0
              ? List.generate(35, (i) => _action(i + 1))
              : [_action(30), _action(31), _action(32)],
        );
      },
      fetchPost: (id) async => _post(id, owner: id == 32 ? 3 : 42),
      isCurrent: () => true,
    );

    await run();
    expect(offsets, [0]);
    expect(scan.countedPosts, 30);
    expect(scan.counts.single.value, 60);
    expect(scan.hasMore, isTrue);
    await run();
    expect(offsets, [0, 30]);
    expect(scan.countedPosts, 31);
    expect(scan.counts.single.value, 62);
    expect(scan.skippedPosts, 1);
    expect(scan.hasMore, isFalse);
  });

  test('限流停止本批，重试不重复已有结果；账号变化后不继续处理', () async {
    final scan = ReceivedRetortScan(userId: 42, username: 'owner');
    var current = true;
    var limited = true;
    var pageFetches = 0;
    final requested = <int>[];
    Future<void> run() => scan.scanNext(
      fetchActions: (_) async {
        pageFetches++;
        return UserActionResponse(
          actions: [_action(1), _action(2), _action(3)],
        );
      },
      fetchPost: (id) async {
        requested.add(id);
        if (id == 2 && limited) {
          final request = RequestOptions();
          throw DioException.badResponse(
            statusCode: 429,
            requestOptions: request,
            response: Response<void>(requestOptions: request, statusCode: 429),
          );
        }
        if (id == 2) current = false;
        return _post(id);
      },
      isCurrent: () => current,
    );
    await expectLater(run(), throwsA(isA<DioException>()));
    expect(scan.countedPosts, 1);
    limited = false;
    await run();
    expect(pageFetches, 1);
    expect(requested, [1, 2, 2]);
    expect(scan.countedPosts, 1);
  });
}
