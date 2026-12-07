/// 水源客户端的站点与应用身份，避免跨站点复用认证和深链。
abstract final class SiteConfig {
  static const String baseUrl = 'https://shuiyuan.sjtu.edu.cn';
  static const String host = 'shuiyuan.sjtu.edu.cn';
  static const String appName = '水源社区';
  static const String repositoryUrl = 'https://github.com/Labyrinth0419/ShuiyuanApp';
  static const String appScheme = 'shuiyuanapp';
  static const String loginUrl = '$baseUrl/auth/jaccount';
  static const String mediaHost = 'shuiyuan.s3.jcloud.sjtu.edu.cn';
  static const int defaultMaxImageBytes = 20 * 1024 * 1024;
  static const int defaultMaxAttachmentBytes = 200 * 1024 * 1024;

  // 未指定本分支的发布源时禁用更新，防止安装回上游 Linux.do 客户端。
  static const String updateRepository = String.fromEnvironment(
    'SHUIYUAN_UPDATE_REPOSITORY',
  );

  static bool isForumUri(Uri uri) =>
      (uri.scheme == 'https' || uri.scheme == 'http') &&
      uri.host.toLowerCase() == host &&
      uri.userInfo.isEmpty &&
      uri.port == (uri.scheme == 'https' ? 443 : 80);

  static bool isLoginReturnUri(Uri uri) =>
      isForumUri(uri) && uri.scheme == 'https';
}
