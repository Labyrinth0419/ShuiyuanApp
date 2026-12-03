import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/services/discourse/discourse_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('原生赞和贴表情使用四种独立请求，只解析对应的服务端结果', () async {
    final service = DiscourseService();
    final requests = <RequestOptions>[];
    final stub = InterceptorsWrapper(
      onRequest: (r, handler) {
        requests.add(r);
        handler.resolve(
          Response(
            requestOptions: r,
            statusCode: 200,
            data: r.path.startsWith('/retorts/')
                ? {
                    'retorts': [
                      if (r.method == 'PUT')
                        {
                          'emoji': 'wave',
                          'usernames': ['a'],
                        },
                    ],
                    'my_retorts': [
                      if (r.method == 'PUT') {'emoji': 'wave'},
                    ],
                  }
                : {
                    'actions_summary': [
                      {'id': 2, 'count': r.method == 'POST' ? 1 : 0},
                    ],
                  },
          ),
        );
      },
    );
    service.dio.interceptors.insert(0, stub);
    addTearDown(() => service.dio.interceptors.remove(stub));
    expect((await service.likePost(42)).single['count'], 1);
    expect((await service.unlikePost(42)).single['count'], 0);
    expect(
      (await service.setPostRetort(42, 'wave', withdraw: false)).single.mine,
      true,
    );
    expect(await service.setPostRetort(42, 'wave', withdraw: true), isEmpty);
    expect(requests.map((r) => (r.method, r.path)).toList(), [
      ('POST', '/post_actions'),
      ('DELETE', '/post_actions/42'),
      ('PUT', '/retorts/42.json'),
      ('DELETE', '/retorts/42.json'),
    ]);
    expect(requests.first.data, {'id': 42, 'post_action_type_id': 2});
    expect(requests[1].queryParameters, {'post_action_type_id': 2});
    for (final request in requests.skip(2)) {
      expect(request.data, {'retort': 'wave'});
    }
  });
}
