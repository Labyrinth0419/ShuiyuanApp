part of 'discourse_service.dart';

/// 对齐 SSO、扫码和授权登录的会话收口，不直接处理统一认证密码。
mixin _LoginMixin on _DiscourseServiceBase, _AuthMixin {
  @override
  Future<void> finalizeNativeLoginSuccess(String identifier) async {
    AuthSession().advance();

    final token = await _cookieJar.getTToken() ?? '';
    if (token.isEmpty) {
      debugPrint('[DiscourseLogin] 警告: 登录成功但 jar 没拿到 _t');
    }

    await saveUsername(identifier);
    if (token.isNotEmpty) setToken(token);
    final forceBrowserSessionSync = !WebViewSessionCookieRefreshService.instance
        .hasFreshSyncForToken(token);

    var loginReadyNotified = false;
    try {
      await LoginReadyCoordinator(
            hydrateFromHtml: PreloadedDataService().hydrateFromHtml,
            refreshPreloadedData: PreloadedDataService().refresh,
            notifyLoginReady: (t) {
              loginReadyNotified = true;
              onLoginSuccess(
                t,
                forceBrowserSessionSync: forceBrowserSessionSync,
              );
            },
          )
          .finalize(token: token, pageHtml: null)
          .timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('[DiscourseLogin] PreloadedData 收尾失败/超时: $e');
    } finally {
      // 兜底广播, 避免 UI 卡在"同步登录中"
      if (!loginReadyNotified) {
        onLoginSuccess(token, forceBrowserSessionSync: forceBrowserSessionSync);
      }
    }
  }
}
