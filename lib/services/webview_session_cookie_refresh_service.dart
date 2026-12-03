import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../config/site_config.dart';
import 'auth_session.dart';
import 'log/log_writer.dart';
import 'network/cookie/boundary_sync_service.dart';
import 'network/cookie/cookie_jar_service.dart';

/// 供认证恢复链统一判断会话同步结果。
class SessionBootstrapResult {
  const SessionBootstrapResult.success()
    : ok = true,
      cfBlocked = false,
      status = null,
      phase = null;

  const SessionBootstrapResult.failure({
    this.cfBlocked = false,
    this.status,
    this.phase,
  }) : ok = false;

  final bool ok;
  final bool cfBlocked;
  final int? status;
  final String? phase;
}

/// 同步真实的 Discourse 会话，不执行其他社区的指纹插件或伪造 Cookie。
class WebViewSessionCookieRefreshService {
  WebViewSessionCookieRefreshService._();
  static final instance = WebViewSessionCookieRefreshService._();

  final _jar = CookieJarService();
  DateTime? _lastSuccessAt;
  String? _lastSuccessToken;

  DateTime? get lastSuccessAt => _lastSuccessAt;

  void markSynced({
    String reason = 'external',
    String? tToken,
    bool? hasRuntimeCookie,
  }) {
    _lastSuccessAt = DateTime.now();
    _lastSuccessToken = tToken;
  }

  bool hasFreshSyncForToken(String? token) =>
      token != null &&
      token.isNotEmpty &&
      token == _lastSuccessToken &&
      _lastSuccessAt != null &&
      DateTime.now().difference(_lastSuccessAt!) < const Duration(minutes: 15);

  void resetSessionState({String reason = 'logout'}) {
    _lastSuccessAt = null;
    _lastSuccessToken = null;
  }

  /// 水源无需额外的运行态指纹 Cookie，native 会话由响应与 CSRF 链维护。
  Future<SessionBootstrapResult> ensureSynced({
    String reason = 'unknown',
    bool force = false,
  }) async {
    if (!_jar.isInitialized) await _jar.initialize();
    final token = await _jar.getTToken();
    if (token == null || token.isEmpty) {
      return const SessionBootstrapResult.failure(phase: 'no_t');
    }
    markSynced(reason: reason, tToken: token);
    return const SessionBootstrapResult.success();
  }

  void ensureInBackground({String reason = 'unknown', bool force = false}) {
    unawaited(
      ensureSynced(reason: reason, force: force).catchError((Object e) {
        debugPrint('[WebViewSessionSync] 会话检查失败: ${e.runtimeType}');
        return const SessionBootstrapResult.failure(phase: 'exception');
      }),
    );
  }

  /// 仅在水源同源页面同步，统一认证服务的 Cookie 不进入论坛 CookieJar。
  Future<SessionBootstrapResult> runOnController(
    InAppWebViewController controller, {
    String reason = 'unknown',
    Duration timeout = const Duration(seconds: 8),
    bool Function()? isCancelled,
    Future<void>? cancellationSignal,
  }) async {
    final generation = AuthSession().generation;
    bool cancelled() =>
        isCancelled?.call() == true || !AuthSession().isValid(generation);
    if (cancelled()) {
      return const SessionBootstrapResult.failure(phase: 'cancelled');
    }
    try {
      final url = await controller.getUrl().timeout(timeout);
      if (url == null ||
          !SiteConfig.isLoginReturnUri(Uri.parse(url.toString()))) {
        return const SessionBootstrapResult.failure(phase: 'foreign_origin');
      }
      if (cancelled()) {
        return const SessionBootstrapResult.failure(phase: 'cancelled');
      }
      await BoundarySyncService.instance
          .syncFromWebView(
            currentUrl: url.toString(),
            controller: controller,
            cookieNames: null,
            allowLowConfidenceSessionCookies: true,
            requestGeneration: generation,
            trusted: true,
          )
          .timeout(timeout);
      if (cancelled()) {
        return const SessionBootstrapResult.failure(phase: 'cancelled');
      }
      final token = await _jar.getTToken();
      if (token == null || token.isEmpty) {
        return const SessionBootstrapResult.failure(phase: 'no_t');
      }
      markSynced(reason: reason, tToken: token);
      return const SessionBootstrapResult.success();
    } on TimeoutException {
      return const SessionBootstrapResult.failure(phase: 'timeout');
    } catch (e) {
      debugPrint('[WebViewSessionSync] 同步失败: ${e.runtimeType}');
      return const SessionBootstrapResult.failure(phase: 'controller_error');
    }
  }

  /// 诊断只记录 Cookie 名称，不记录值或认证回调参数。
  Future<void> logCookieSummary({
    required String reason,
    bool? bootstrapOk,
    String? endpoint,
    int? status,
  }) async {
    final details = await _jar.getCookieDiagnosticsForRequest(
      Uri.parse(SiteConfig.baseUrl),
    );
    LogWriter.instance.write({
      'timestamp': DateTime.now().toIso8601String(),
      'level': 'info',
      'type': 'cookie_trace',
      'event': 'webview_session_cookie_summary',
      'message': '水源会话 Cookie 摘要',
      'reason': reason,
      'cookieNames': details.map((cookie) => cookie['name']).toList(),
      'bootstrapOk': ?bootstrapOk,
      'status': ?status,
    });
  }
}
