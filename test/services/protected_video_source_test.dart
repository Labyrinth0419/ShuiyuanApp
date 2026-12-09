import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxdo_render/fluxdo_render.dart';
import 'package:shuiyuanapp/services/media/protected_video_source.dart';
import 'package:shuiyuanapp/services/network/flux_request_spec.dart';
import 'package:shuiyuanapp/utils/url_helper.dart';

void main() {
  const path = '/secure-uploads/original/3X/example.mp4';
  final source = Uri.parse('https://shuiyuan.sjtu.edu.cn$path');
  const signedUrl =
      'https://shuiyuan.s3.jcloud.sjtu.edu.cn/example.mp4?signature=fixture';

  Dio responding(int status, String location, List<RequestOptions> requests) =>
      Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options);
              final response = Response<void>(
                requestOptions: options,
                statusCode: status,
                headers: Headers.fromMap({
                  'location': [location],
                }),
              );
              if (options.validateStatus(status)) {
                handler.resolve(response);
              } else {
                handler.reject(
                  DioException.badResponse(
                    statusCode: status,
                    requestOptions: options,
                    response: response,
                  ),
                );
              }
            },
          ),
        );

  test('水源 118125 主楼的 video/source 走原站鉴权并保留分段播放地址', () async {
    final nodes = ParagraphParser().parse(
      '<video width="100%" height="100%" preload="metadata" controls><source src="$path"></video>',
    );
    final src = nodes.whereType<VideoNode>().single.src;
    final requests = <RequestOptions>[];
    final client = responding(302, signedUrl, requests);
    addTearDown(client.close);
    expect(
      await ProtectedVideoSource(
        client: client,
      ).resolve(Uri.parse(UrlHelper.resolveUrlWithCdn(src))),
      Uri.parse(signedUrl),
    );
    expect(requests.single.uri, source);
    expect(requests.single.method, 'HEAD');
    expect(requests.single.followRedirects, isFalse);
    expect(requests.single.spec.skipRedirect, isTrue);
  });

  test('外站视频不走水源鉴权，403 和非水源对象存储重定向不交给播放器', () async {
    final requests = <RequestOptions>[];
    final denied = responding(403, '', requests);
    addTearDown(denied.close);
    final external = Uri.parse('https://example.org$path');
    expect(
      await ProtectedVideoSource(client: denied).resolve(external),
      external,
    );
    expect(requests, isEmpty);
    await expectLater(
      ProtectedVideoSource(client: denied).resolve(source),
      throwsA(isA<DioException>()),
    );

    final unexpected = responding(
      302,
      'https://external.example/a.mp4',
      requests,
    );
    addTearDown(unexpected.close);
    await expectLater(
      ProtectedVideoSource(client: unexpected).resolve(source),
      throwsStateError,
    );
  });
}
