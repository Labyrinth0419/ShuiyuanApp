import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/config/site_config.dart';
import 'package:shuiyuanapp/models/topic.dart';

void main() {
  final cookie = Platform.environment['SHUIYUAN_COOKIE'];
  test(
    '只读验证水源会话、站点结构与话题列表',
    () async {
      final client = HttpClient();
      client.connectionTimeout = const Duration(seconds: 30);
      client.userAgent =
          'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
          'AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36';
      try {
        Future<Map<String, dynamic>> get(String path) async {
          final request = await client.getUrl(
            Uri.parse('${SiteConfig.baseUrl}$path'),
          );
          request.followRedirects = false;
          request.headers.set(HttpHeaders.cookieHeader, cookie!);
          request.headers.set(HttpHeaders.acceptHeader, 'application/json');
          final response = await request.close().timeout(
            const Duration(seconds: 30),
          );
          expect(response.statusCode, 200, reason: '仅报告请求路径：$path');
          return jsonDecode(await utf8.decoder.bind(response).join())
              as Map<String, dynamic>;
        }

        final session = await get('/session/current.json');
        expect(session['current_user'] is Map, isTrue);
        final site = await get('/site.json');
        final providers = site['auth_providers'] as List;
        expect(providers.any((p) => p['name'] == 'jaccount'), isTrue);
        final latest = await get('/latest.json');
        final topics = TopicListResponse.fromJson(latest);
        expect(topics.topics.isNotEmpty, isTrue);
        expect(topics.topics.every((topic) => topic.id > 0), isTrue);
      } finally {
        client.close(force: true);
      }
    },
    skip: cookie == null || cookie.isEmpty
        ? '仅在显式设置 SHUIYUAN_COOKIE 时运行，不将凭证写入仓库。'
        : false,
  );
}
