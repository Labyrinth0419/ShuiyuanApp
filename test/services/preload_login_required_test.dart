import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/config/site_config.dart';
import 'package:shuiyuanapp/services/preloaded_data_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final (url, login) in [
    ('https://jaccount.sjtu.edu.cn/jaccount/jalogin', true),
    ('${SiteConfig.baseUrl}/login', true),
    ('${SiteConfig.baseUrl}/auth/jaccount', true),
    (SiteConfig.baseUrl, false),
    ('https://jaccount.sjtu.edu.cn.example.org/', false),
    ('https://jaccount.sjtu.edu.cn:444/', false),
    ('https://user@jaccount.sjtu.edu.cn/', false),
    ('http://jaccount.sjtu.edu.cn/', false),
  ]) {
    test('首页 HTTP 200 按最终地址分类：$url', () async {
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (r, h) {
              h.resolve(
                Response(
                  requestOptions: r,
                  statusCode: 200,
                  redirects: [RedirectRecord(302, 'GET', Uri.parse(url))],
                  data: '<html>不是论坛预加载数据</html>',
                ),
              );
            },
          ),
        );
      final preload = PreloadedDataService.withClient(dio);
      await expectLater(
        preload.ensureLoaded(),
        throwsA(login ? isA<PreloadLoginRequired>() : isA<FormatException>()),
      );
      expect(preload.isLoaded, isFalse);
    });
  }
}
