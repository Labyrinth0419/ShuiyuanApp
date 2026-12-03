import '../site_customization.dart';
import '../site_config.dart';

/// 仅声明水源支持的定制，不沿用其他社区的插件与用户特效。
const shuiyuanCustomization = SiteCustomization(
  linkSecurityConfig: LinkSecurityConfig(
    internalDomains: [SiteConfig.host],
    trustedDomains: [
      SiteConfig.mediaHost,
      'jaccount.sjtu.edu.cn',
      'my.sjtu.edu.cn',
    ],
    riskyDomains: ['bit.ly', 'tinyurl.com', 't.co', 'short.link'],
  ),
);
