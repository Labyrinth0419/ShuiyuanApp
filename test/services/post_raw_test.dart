import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/services/discourse/discourse_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('读取 raw 仅发 GET，缺失或无权读取时不以 cooked 替代', () async {
    final service = DiscourseService();
    final requests = <RequestOptions>[];
    const raw = '  **原文**\n\n';
    final stub = InterceptorsWrapper(
      onRequest: (r, handler) {
        requests.add(r);
        if (requests.length == 3) {
          handler.reject(
            DioException(
              requestOptions: r,
              type: DioExceptionType.badResponse,
              response: Response(
                requestOptions: r,
                statusCode: 403,
                data: {
                  'errors': ['无权读取'],
                },
              ),
            ),
          );
          return;
        }
        handler.resolve(
          Response(
            requestOptions: r,
            statusCode: 200,
            data: {
              if (requests.length == 1) 'raw': raw,
              'cooked': '<p>渲染后的正文</p>',
            },
          ),
        );
      },
    );
    service.dio.interceptors.insert(0, stub);
    addTearDown(() => service.dio.interceptors.remove(stub));
    expect(await service.getPostRaw(42), raw);
    expect(await service.getPostRaw(42), isNull);
    expect(await service.getPostRaw(42), isNull);
    expect(requests, hasLength(3));
    for (final request in requests) {
      expect((request.method, request.path), ('GET', '/posts/42.json'));
      expect(request.data, isNull);
    }
  });
}
