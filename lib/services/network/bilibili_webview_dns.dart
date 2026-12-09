import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import 'bilibili_dns.dart';

bool isBilibiliWebUrl(String url) {
  final uri = Uri.tryParse(url);
  return uri != null &&
      (uri.scheme == 'https' || uri.scheme == 'http') &&
      isBilibiliHost(uri.host);
}

/// 返回 null 表示 WebView 不支持按域名分流；Windows 返回隔离的环境。
Future<({WebViewEnvironment? environment})?> prepareBilibiliWebViewDns() =>
    _preparation ??= _prepare();

Future<({WebViewEnvironment? environment})?>? _preparation;

Future<({WebViewEnvironment? environment})?> _prepare() async {
  if (kIsWeb || Platform.isLinux) return null;
  if (Platform.isWindows) {
    final proxy = await BilibiliDns.instance.proxyEndpoint();
    final support = await getApplicationSupportDirectory();
    // 不替换水源共用的环境和 Cookie；只有 B 站网页使用这个 PAC。
    final environment = await WebViewEnvironment.create(
      settings: WebViewEnvironmentSettings(
        userDataFolder: path.join(support.path, 'webview2-bilibili'),
        additionalBrowserArguments:
            '--proxy-pac-url=${proxy.resolve('/bilibili.pac')}',
      ),
    );
    return (environment: environment);
  }
  if (Platform.isAndroid) {
    if (!await WebViewFeature.isFeatureSupported(
      WebViewFeature.PROXY_OVERRIDE_REVERSE_BYPASS,
    )) {
      return null;
    }
    final proxy = await BilibiliDns.instance.proxyEndpoint();
    await ProxyController.instance().setProxyOverride(
      settings: ProxySettings(
        proxyRules: [ProxyRule(url: proxy.toString())],
        reverseBypassEnabled: true,
        bypassRules: [
          for (final domain in bilibiliDomains) ...[domain, '*.$domain'],
        ],
      ),
    );
    return (environment: null);
  }
  if (Platform.isIOS || Platform.isMacOS) {
    final proxy = await BilibiliDns.instance.proxyEndpoint();
    try {
      await ProxyController.instance().setProxyOverride(
        settings: ProxySettings(
          proxyRules: [
            ProxyRule(
              url: proxy.toString(),
              matchDomains: bilibiliDomains,
              allowFailover: false,
            ),
          ],
        ),
      );
      return (environment: null);
    } on MissingPluginException {
      // WKWebsiteDataStore 的代理配置要求 iOS 17 / macOS 14。
      return null;
    }
  }
  return null;
}

bool _didNotify = false;

bool shouldNotifyBilibiliWebViewSystemDns() {
  if (_didNotify) return false;
  _didNotify = true;
  return true;
}
