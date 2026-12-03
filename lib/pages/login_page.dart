import 'package:flutter/material.dart';

import '../config/site_config.dart';
import 'webview_login_page.dart';

/// 交我办 / jAccount 统一认证在站点原始页面完成，不在客户端收集密码。
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) =>
      const WebViewLoginPage(initialUrl: SiteConfig.loginUrl);
}
