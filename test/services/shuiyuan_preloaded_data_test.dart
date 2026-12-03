import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/services/preloaded_data_service.dart';
import 'package:shuiyuanapp/services/discourse/discourse_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = PreloadedDataService();
  tearDown(service.reset);

  test('兼容水源旧式 HTML 预加载、jAccount 和独立对象存储', () async {
    final preload = {
      'currentUser': jsonEncode({'id': 1, 'username': 'test_user'}),
      'site': jsonEncode({
        'categories': [
          {'id': 10, 'name': '测试分类', 'slug': 'test', 'color': '0088CC'},
        ],
        'auth_providers': [
          {'name': 'jaccount', 'title_override': 'with jAccount'},
        ],
      }),
      'siteSettings': jsonEncode({
        'title': '水源社区',
        'login_required': true,
        'enable_local_logins': false,
        'discourse_reactions_enabled': false,
        'discourse_reactions_enabled_reactions': 'heart|+1',
        'max_attachment_size_kb': 204800,
        'max_image_size_kb': 20480,
      }),
    };
    final html =
        '<div id="data-preloaded" data-preloaded="${htmlEscape.convert(jsonEncode(preload))}"></div>'
        '<meta id="data-discourse-setup" data-base-url="https://shuiyuan.sjtu.edu.cn" '
        'data-s3-cdn="https://shuiyuan.s3.jcloud.sjtu.edu.cn" '
        'data-s3-base-url="//shuiyuan.s3.jcloud.sjtu.edu.cn">';
    expect(await service.hydrateFromHtml(html), isTrue);
    expect(service.currentUserSync?['username'], 'test_user');
    expect(service.siteSettingsSync?['enable_local_logins'], isFalse);
    expect((await service.getCategories())!.single.id, 10);
    expect(service.s3CdnUrl, 'https://shuiyuan.s3.jcloud.sjtu.edu.cn');
    expect(service.enabledReactionsSync, isEmpty);
    expect(DiscourseService.maxMediaUploadBytes, 200 * 1024 * 1024);
  });
}
