import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/config/site_config.dart';
import 'package:shuiyuanapp/config/sites/shuiyuan.dart';

void main() {
  test('水源身份与空的默认插件列表', () {
    expect(SiteConfig.baseUrl, 'https://shuiyuan.sjtu.edu.cn');
    expect(SiteConfig.loginUrl, 'https://shuiyuan.sjtu.edu.cn/auth/jaccount');
    expect(SiteConfig.appName, '水源社区');
    expect(SiteConfig.appScheme, 'shuiyuanapp');
    expect(shuiyuanCustomization.plugins, isEmpty);
    expect(shuiyuanCustomization.avatarGlowRules, isEmpty);
    expect(shuiyuanCustomization.linkSecurityConfig!.internalDomains, [
      'shuiyuan.sjtu.edu.cn',
    ]);
  });

  test('仅接管本站标准端口，统一认证回调必须为 HTTPS', () {
    expect(
      SiteConfig.isForumUri(Uri.parse('${SiteConfig.baseUrl}/t/123')),
      isTrue,
    );
    expect(
      SiteConfig.isForumUri(Uri.parse('http://shuiyuan.sjtu.edu.cn/t/123')),
      isTrue,
    );
    for (final url in [
      'https://linux.do/t/123',
      'https://shuiyuan.sjtu.edu.cn.evil.example/t/123',
      'https://jaccount.sjtu.edu.cn/t/123',
      'https://www.shuiyuan.sjtu.edu.cn/t/123',
      'https://user@shuiyuan.sjtu.edu.cn/t/123',
      'https://shuiyuan.sjtu.edu.cn:8443/t/123',
      'ftp://shuiyuan.sjtu.edu.cn/t/123',
    ]) {
      expect(SiteConfig.isForumUri(Uri.parse(url)), isFalse, reason: url);
    }
    expect(
      SiteConfig.isLoginReturnUri(Uri.parse('http://shuiyuan.sjtu.edu.cn/')),
      isFalse,
    );
    expect(
      SiteConfig.isLoginReturnUri(Uri.parse('${SiteConfig.baseUrl}/')),
      isTrue,
    );
  });
}
