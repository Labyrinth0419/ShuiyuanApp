import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../l10n/s.dart';
import '../../services/network/bilibili_webview_dns.dart';
import '../../services/toast_service.dart';

/// 等域名分流设置生效再创建 B 站 WebView。
class BilibiliWebViewDnsGate extends StatefulWidget {
  const BilibiliWebViewDnsGate({super.key, required this.builder});

  final Widget Function(WebViewEnvironment? environment) builder;

  @override
  State<BilibiliWebViewDnsGate> createState() => _BilibiliWebViewDnsGateState();
}

class _BilibiliWebViewDnsGateState extends State<BilibiliWebViewDnsGate> {
  late final _preparation = _prepare();

  Future<WebViewEnvironment?> _prepare() async {
    final settings = await prepareBilibiliWebViewDns();
    if (settings == null && mounted && shouldNotifyBilibiliWebViewSystemDns()) {
      ToastService.show(context.l10n.mediaPlayer_bilibiliSystemDns);
    }
    return settings?.environment;
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<WebViewEnvironment?>(
    future: _preparation,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Center(
          child: Text(
            context.l10n.mediaPlayer_bilibiliDnsError,
            textAlign: TextAlign.center,
          ),
        );
      }
      if (snapshot.connectionState != ConnectionState.done) {
        return const Center(child: CircularProgressIndicator());
      }
      return widget.builder(snapshot.data);
    },
  );
}
