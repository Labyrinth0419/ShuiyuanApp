import 'dart:async';
import 'dart:collection';

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:app_icons/app_icons.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:m3e_ui/m3e_ui.dart';
import '../constants.dart';
import '../config/site_config.dart';
import 'package:url_launcher/url_launcher.dart';


import '../services/auth_session.dart';
import '../services/discourse/discourse_service.dart';
import '../services/preloaded_data_service.dart';
import '../services/network/cookie/boundary_sync_service.dart';
import '../services/network/cookie/cookie_jar_service.dart';
import '../services/network/cookie/csrf_token_service.dart';
import '../services/network/cookie/webview_cookie_priming.dart';
import '../services/toast_service.dart';
import '../services/webview_settings.dart';
import '../services/webview_session_cookie_refresh_service.dart';
import '../services/windows_webview_environment_service.dart';
import '../services/log/log_writer.dart';
import '../services/login_ready_coordinator.dart';

import '../l10n/s.dart';


/// WebView 登录页面（统一使用 flutter_inappwebview）
class WebViewLoginPage extends ConsumerStatefulWidget {
  /// 初始加载的 URL，默认为登录页面
  /// 用于邮箱链接登录等场景，可传入 email-login URL
  final String? initialUrl;

  const WebViewLoginPage({super.key, this.initialUrl});

  @override
  ConsumerState<WebViewLoginPage> createState() => _WebViewLoginPageState();
}

class _WebViewLoginPageState extends ConsumerState<WebViewLoginPage> {

  // jAccount 对带应用包名的 Android WebView 隐藏交我办入口；仅登录页沿用课表的 iPhone UA。
  static const _androidLoginUserAgent =
      'Mozilla/5.0 (iPhone; CPU iPhone OS 13_2_3 like Mac OS X) '
      'AppleWebKit/605.1.15 (KHTML, like Gecko) Version/13.0.3 '
      'Mobile/15E148 Safari/604.1 Edg/89.0.4389.72';

  final _service = DiscourseService();
  final _cookieJar = CookieJarService();

  final int _flowGeneration = AuthSession().generation;
  final Uri _baseUri = Uri.parse(AppConstants.baseUrl);
  InAppWebViewController? _controller;
  bool _isLoading = true;
  bool _loginHandled = false;
  bool _loginInProgress = false;
  bool _isCompletingLogin = false;
  String? _lastHomeResponseUrl;
  String _url = AppConstants.baseUrl;
  double _progress = 0;

  Future<void>? _initialCookieFlushFuture;



  /// 对话框期间用静态截图盖住 WebView，避免 BackdropFilter 对
  /// hybrid composition 实时回读造成的卡顿。
  Uint8List? _webViewSnapshot;

  @override
  void initState() {
    super.initState();
    // v0.4.0: WV cookie 重灌 (取代 RawSetCookieQueue.flush + 启动自检)
    _initialCookieFlushFuture = WebViewCookiePriming.instance.prime(
      AppConstants.baseUrl,
    );

  }


  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final windowsWebViewEnvironment =
        WindowsWebViewEnvironmentService.instance.environment;
    final loginSettings = WebViewSettings.visible
      ..useShouldOverrideUrlLoading = true;
    if (Platform.isAndroid) {
      loginSettings.userAgent = _androidLoginUserAgent;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.webviewLogin_title),
        actions: [
          IconButton(
            icon: const Icon(Symbols.content_paste_rounded),
            tooltip: context.l10n.webviewLogin_emailLoginPaste,
            onPressed: _pasteEmailLoginLink,
          ),
          IconButton(
            icon: const Icon(Symbols.refresh_rounded),
            onPressed: () => _controller?.reload(),
            tooltip: context.l10n.common_refresh,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isLoading || _isCompletingLogin)
            M3eLinearProgress(
              value: _isCompletingLogin ? null : _progress,
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Row(
              children: [
                Icon(
                  Symbols.lock_rounded,
                  size: 14,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _url,
                    style: Theme.of(context).textTheme.bodySmall,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Offstage(
                  offstage: _webViewSnapshot != null,
                  child: WebViewSettings.wrapWithScrollFix(
                    InAppWebView(
                      webViewEnvironment: windowsWebViewEnvironment,
                      initialSettings: loginSettings,
                      shouldOverrideUrlLoading: _handleAuthNavigation,
                      initialUserScripts: UnmodifiableListView([
                        ...WebViewSettings.compatPolyfillScripts,
                        UserScript(
                          source: '''
                          new MutationObserver(function(_, obs) {
                            var el = document.querySelector('#data-preloaded, [data-preloaded]');
                            if (!el) return;
                            obs.disconnect();
                            var parts = [el.outerHTML];
                            document.querySelectorAll('meta[name]').forEach(function(m) {
                              parts.push(m.outerHTML);
                            });
                            var setup = document.getElementById('data-discourse-setup');
                            if (setup) parts.push(setup.outerHTML);
                            window.__rawPreloaded = parts.join('\\n');
                          }).observe(document.documentElement, {childList: true, subtree: true});
                        ''',
                          injectionTime:
                              UserScriptInjectionTime.AT_DOCUMENT_START,
                        ),
                      ]),
                      onWebViewCreated: (controller) async {
                        _controller = controller;
                        // 老 WKWebView 的 JS 运行时错误回传到 LogWriter，
                        // 避免 Discourse 升级用了新 ES API 时出现无声白屏。
                        WebViewSettings.registerJsErrorReporter(controller);
                        // 等待 cookie flush 完成再加载 URL，
                        // 确保 WebView 引擎初始化后 cookie 已就位
                        await _awaitInitialCookieFlush();
                        await controller.loadUrl(
                          urlRequest: URLRequest(
                            url: WebUri(
                              widget.initialUrl ?? SiteConfig.loginUrl,
                            ),
                          ),
                        );
                        // Android: 启用 WebAuthn/PassKey 支持
                        if (Platform.isAndroid) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            const MethodChannel(
                              'com.shuiyuanapp/webauthn',
                            ).invokeMethod('enableWebAuthentication');
                          });
                        }
                      },
                      onLoadStart: (controller, url) => setState(() {
                        _isLoading = true;
                        _url = url?.toString() ?? '';
                        _lastHomeResponseUrl = null;
                      }),
                      onProgressChanged: (controller, progress) =>
                          setState(() => _progress = progress / 100),
                      onLoadResource: (controller, resource) {
                        _handleLoadedResource(controller, resource);
                      },
                      onLoadStop: (controller, url) async {
                        setState(() {
                          _isLoading = false;
                          _url = url?.toString() ?? '';
                        });
                        _recheckCount = 0;
                        await WebViewSettings.injectScrollFix(controller);



                        // 自动检测登录状态
                        await _checkLoginStatus(
                          controller,
                          currentUrl: url?.toString(),
                        );
                      },
                      onUpdateVisitedHistory: (controller, url, isReload) {
                        if (!_loginHandled && isReload != true) {
                          // SPA 路由变化时也尝试检测登录状态
                          _recheckCount = 0;
                          _checkLoginStatus(
                            controller,
                            currentUrl: url?.toString(),
                          );
                        }
                      },
                    ),
                    getController: () => _controller,
                  ),
                ),
                if (_webViewSnapshot != null)
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: Image.memory(
                        _webViewSnapshot!,
                        fit: BoxFit.cover,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                if (_isCompletingLogin)
                  Positioned.fill(
                    child: ColoredBox(
                      color: Theme.of(
                        context,
                      ).colorScheme.surface.withValues(alpha: 0.88),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircularProgressIndicator(),
                            const SizedBox(height: 16),
                            Text(context.l10n.webviewLogin_loginSuccess),
                            const SizedBox(height: 8),
                            Text(
                              '正在同步登录状态...',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 从剪贴板粘贴邮箱登录链接
  Future<NavigationActionPolicy> _handleAuthNavigation(
    InAppWebViewController controller,
    NavigationAction action,
  ) async {
    final uri = action.request.url;
    if (uri == null) return NavigationActionPolicy.CANCEL;
    if (uri.scheme == 'https' || uri.scheme == 'http' ||
        uri.scheme == 'about') {
      return NavigationActionPolicy.ALLOW;
    }
    // 交我办的应用跳转由系统处理，认证回调仍由水源 HTTPS 页面确认。
    if (action.isForMainFrame &&
        const {'sjtuim', 'jaccount'}.contains(uri.scheme)) {
      await launchUrl(Uri.parse(uri.toString()),
          mode: LaunchMode.externalApplication);
    }
    return NavigationActionPolicy.CANCEL;
  }

  Future<void> _pasteEmailLoginLink() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';

    if (text.isEmpty) {
      ToastService.showError(S.current.webviewLogin_emailLoginInvalidLink);
      return;
    }

    // 验证是否为有效的邮箱登录链接
    final uri = Uri.tryParse(text);
    if (uri == null || !SiteConfig.isLoginReturnUri(uri) ||
        !uri.path.startsWith('/session/email-login/')) {
      ToastService.showError(S.current.webviewLogin_emailLoginInvalidLink);
      return;
    }

    // 在 WebView 中加载该链接
    _controller?.loadUrl(urlRequest: URLRequest(url: WebUri(text)));
  }

  /// 检测登录状态，登录成功自动关闭
  Future<void> _checkLoginStatus(
    InAppWebViewController controller, {
    String? currentUrl,
  }) async {
    if (!mounted || _loginHandled || _loginInProgress) return;
    currentUrl = (await controller.getUrl())?.toString();
    final currentUri = Uri.tryParse(currentUrl ?? '');
    if (currentUri == null || !SiteConfig.isLoginReturnUri(currentUri)) return;
    _loginInProgress = true;

    try {
      final username = await _readCurrentUsername(controller);
      if (username == null || username.isEmpty) {
        if (_lastHomeResponseUrl != null &&
            _isHomePageUrl(_lastHomeResponseUrl)) {
          _scheduleLoginRecheck(controller);
        }
        return;
      }

      currentUrl = (await controller.getUrl())?.toString();
      await _awaitInitialCookieFlush();
      if (mounted && !_isCompletingLogin) {
        setState(() {
          _isCompletingLogin = true;
          _isLoading = true;
        });
      }

      await BoundarySyncService.instance.syncFromWebView(
        currentUrl: currentUrl,
        controller: controller,
        cookieNames: null,
        excludeCookieNames: CookieJarService.authCookieNames,
        requestGeneration: _flowGeneration,
      );
      final tToken = await _readTTokenFromWebView(
        controller,
        currentUrl: currentUrl,
      );
      if (tToken == null || tToken.isEmpty) {
        if (mounted && _isCompletingLogin) {
          setState(() {
            _isCompletingLogin = false;
            _isLoading = false;
          });
        }
        debugPrint('[Login] 已检测到 currentUser=$username，但尚未读到 _t，等待后续同步');
        _scheduleLoginRecheck(controller);
        return;
      }
      if (!AuthSession().isValid(_flowGeneration)) {
        if (mounted && _isCompletingLogin) {
          setState(() {
            _isCompletingLogin = false;
            _isLoading = false;
          });
        }
        debugPrint('[Login] 登录 WebView 流程已过期，跳过会话同步');
        return;
      }

      _loginHandled = true;
      final finalToken = await _finalizeLoginBeforeExit(
        controller,
        username: username,
        currentUrl: currentUrl,
        webViewToken: tToken,
      );
      final browserSessionSynced = await _syncRuntimeCookiesBeforeLoginReady(
        controller,
        currentUrl: currentUrl,
        requestGeneration: AuthSession().generation,
        token: finalToken,
      );
      String? pageHtml;
      try {
        pageHtml =
            await controller.evaluateJavascript(
                  source: 'window.__rawPreloaded || null',
                )
                as String?;
      } catch (_) {}

      await _finalizeLoginBootstrap(
        currentUrl: currentUrl,
        token: finalToken,
        pageHtml: pageHtml,
        browserSessionSynced: browserSessionSynced,
      );

      if (mounted) {
        ToastService.showSuccess(S.current.webviewLogin_loginSuccess);
        Navigator.of(context).pop(true);
      }
    } finally {
      _loginInProgress = false;
    }
  }

  Future<String> _finalizeLoginBeforeExit(
    InAppWebViewController controller, {
    required String username,
    required String? currentUrl,
    required String webViewToken,
  }) async {
    await _service.saveUsername(username);
    await _syncCsrfFromPage(controller);

    // 先切断旧请求，防止登录收口期间旧响应的 Set-Cookie 写入竞争
    AuthSession().advance();
    final loginGeneration = AuthSession().generation;

    await _syncAuthCookiesFromWebView(
      controller,
      currentUrl: currentUrl,
      requestGeneration: loginGeneration,
    );

    final jarToken = await _cookieJar.getTToken();
    final finalToken = (jarToken != null && jarToken.isNotEmpty)
        ? jarToken
        : webViewToken;
    final tokenMatch = jarToken == webViewToken;
    final jarAuthCookies = await _cookieJar.getAuthCookieDiagnosticsForRequest(
      uri: Uri.parse(AppConstants.baseUrl),
    );
    LogWriter.instance.write({
      'timestamp': DateTime.now().toIso8601String(),
      'level': tokenMatch ? 'info' : 'warning',
      'type': 'auth',
      'event': 'login_cookie_finalize',
      'message': tokenMatch ? '登录收口 Cookie 对齐' : '登录收口 Cookie 不一致',
      'currentUrl': currentUrl,
      'username': username,
      'webViewTokenLen': webViewToken.length,
      'jarTokenLen': jarToken?.length,
      'finalTokenLen': finalToken.length,
      'tokenMatch': tokenMatch,
      'jarTokenMissing': jarToken == null || jarToken.isEmpty,
      'jarAuthCookies': jarAuthCookies,
    });
    if (!tokenMatch) {
      debugPrint(
        '[Login] _t 不一致! WebView=${webViewToken.length}chars, Jar=${jarToken?.length}chars',
      );
    }

    _service.setToken(finalToken);
    return finalToken;
  }

  Future<void> _syncAuthCookiesFromWebView(
    InAppWebViewController controller, {
    required String? currentUrl,
    required int requestGeneration,
  }) async {
    await BoundarySyncService.instance.syncFromWebView(
      currentUrl: currentUrl,
      controller: controller,
      cookieNames: CookieJarService.authCookieNames,
      allowLowConfidenceSessionCookies: true,
      requestGeneration: requestGeneration,
    );
  }

  Future<bool> _syncRuntimeCookiesBeforeLoginReady(
    InAppWebViewController controller, {
    required String? currentUrl,
    required int requestGeneration,
    required String token,
  }) async {
    if (!AuthSession().isValid(requestGeneration)) return false;
    final result = await WebViewSessionCookieRefreshService.instance
        .runOnController(controller, reason: 'sso_login_success');
    return result.ok && AuthSession().isValid(requestGeneration);
  }

  Future<void> _finalizeLoginBootstrap({
    required String? currentUrl,
    required String token,
    String? pageHtml,
    required bool browserSessionSynced,
  }) async {
    // PreloadedDataService.refresh 底层 Dio 请求没有显式超时，极端网络下
    // 可能挂住很久；这里整段限时 8 秒，超时也要兜底广播登录成功，
    // 避免用户被永久卡在「正在同步登录状态…」界面。
    const finalizeTimeout = Duration(seconds: 8);

    var loginReadyNotified = false;
    try {
      final reusedPreloaded = await LoginReadyCoordinator(
        hydrateFromHtml: PreloadedDataService().hydrateFromHtml,
        refreshPreloadedData: () async {
          debugPrint('[Login] 当前页面无可复用首页数据，回退到 HTTP refresh');
          await PreloadedDataService().refresh();
        },
        notifyLoginReady: (finalToken) {
          loginReadyNotified = true;
          _service.onLoginSuccess(
            finalToken,
            forceBrowserSessionSync: !browserSessionSynced,
          );
        },
      ).finalize(token: token, pageHtml: pageHtml).timeout(finalizeTimeout);

      final jarToken = await _cookieJar.getTToken();
      final tokenMatch = jarToken == token;
      final jarAuthCookies = await _cookieJar
          .getAuthCookieDiagnosticsForRequest(
            uri: Uri.parse(AppConstants.baseUrl),
          );
      LogWriter.instance.write({
        'timestamp': DateTime.now().toIso8601String(),
        'level': 'info',
        'type': 'lifecycle',
        'event': 'login',
        'message': '用户登录成功',
        'jarTokenLen': jarToken?.length,
        'webViewTokenLen': token.length,
        'tokenMatch': tokenMatch,
        'currentUrl': currentUrl,
        'reusedPreloaded': reusedPreloaded,
        'jarAuthCookies': jarAuthCookies,
      });
    } on TimeoutException {
      debugPrint('[Login] 登录态收尾超时（${finalizeTimeout.inSeconds}s），走兜底广播');
      LogWriter.instance.write({
        'timestamp': DateTime.now().toIso8601String(),
        'level': 'warning',
        'type': 'auth',
        'event': 'login_bootstrap_timeout',
        'message': '登录态收尾超时，已兜底广播登录成功',
        'currentUrl': currentUrl,
        'timeoutSeconds': finalizeTimeout.inSeconds,
      });
    } catch (e) {
      debugPrint('[Login] 登录态收尾失败: $e');
    } finally {
      if (!loginReadyNotified) {
        _service.onLoginSuccess(
          token,
          forceBrowserSessionSync: !browserSessionSynced,
        );
      }
    }
  }

  Future<String?> _readCurrentUsername(
    InAppWebViewController controller,
  ) async {
    try {
      final result = await controller.evaluateJavascript(
        source: '''
        (function() {
          try {
            var meta = document.querySelector('meta[name="current-username"]');
            if (meta && meta.content) return meta.content;
            var preload = document.querySelector('#data-preloaded, [data-preloaded]');
            if (preload) {
              var data = JSON.parse(preload.getAttribute('data-preloaded') || preload.textContent);
              var user = data.currentUser;
              if (typeof user === 'string') user = JSON.parse(user);
              if (user && user.username) return user.username;
            }
            if (typeof Discourse !== 'undefined' && Discourse.User && Discourse.User.current()) {
              return Discourse.User.current().username;
            }
            return null;
          } catch(e) { return null; }
        })();
      ''',
      );

      if (result == null) {
        return null;
      }

      final username = result.toString();
      if (username.isEmpty || username == 'null') {
        return null;
      }
      return username;
    } catch (_) {
      return null;
    }
  }

  Future<void> _syncCsrfFromPage(InAppWebViewController controller) async {
    try {
      final csrf = await controller.evaluateJavascript(
        source: '''
        (function() {
          var meta = document.querySelector('meta[name="csrf-token"]');
          return meta && meta.content ? meta.content : null;
        })();
      ''',
      );
      if (csrf != null &&
          csrf.toString().isNotEmpty &&
          csrf.toString() != 'null') {
        CsrfTokenService().setCsrfToken(csrf.toString());
      }
    } catch (_) {}
  }

  Future<void> _handleLoadedResource(
    InAppWebViewController controller,
    LoadedResource resource,
  ) async {
    final resourceUrl = resource.url?.toString();
    if (!_isHomePageUrl(resourceUrl)) {
      return;
    }

    _lastHomeResponseUrl = resourceUrl;
    debugPrint(
      '[Login] 检测到首页响应: url=$resourceUrl, initiatorType=${resource.initiatorType}',
    );
    await _checkLoginStatus(controller, currentUrl: resourceUrl);
  }

  Future<void> _awaitInitialCookieFlush() async {
    final future = _initialCookieFlushFuture;
    if (future == null) return;
    try {
      await future.timeout(const Duration(seconds: 2));
    } catch (e) {
      debugPrint('[Login] 等待初始 Cookie 回放完成失败: $e');
    }
  }

  Future<String?> _readTTokenFromWebView(
    InAppWebViewController controller, {
    String? currentUrl,
  }) async {
    final cookieManager =
        WindowsWebViewEnvironmentService.instance.cookieManager;
    final candidates = <String>{
      AppConstants.baseUrl,
      '${AppConstants.baseUrl}/',
      if (currentUrl != null && currentUrl.isNotEmpty) currentUrl,
    };

    for (final url in candidates) {
      final cookies = await cookieManager.getCookies(url: WebUri(url));

      for (final cookie in cookies) {
        if (cookie.name == '_t' && cookie.value.isNotEmpty) {
          return cookie.value;
        }
      }
    }

    return _cookieJar.readCookieValueFromController(
      controller,
      '_t',
      currentUrl: currentUrl,
    );
  }

  int _recheckCount = 0;
  static const _maxRechecks = 15;
  static const _recheckInterval = Duration(milliseconds: 500);

  void _scheduleLoginRecheck(InAppWebViewController controller) {
    if (_recheckCount >= _maxRechecks) {
      debugPrint('[Login] 已达最大重试次数($_maxRechecks)，停止重试');
      return;
    }
    _recheckCount++;
    Future.delayed(_recheckInterval, () {
      if (!mounted || _loginHandled || _controller != controller) {
        return;
      }
      _checkLoginStatus(controller);
    });
  }

  bool _isHomePageUrl(String? rawUrl) {
    final uri = Uri.tryParse(rawUrl ?? '');
    if (uri == null) {
      return false;
    }
    if (uri.scheme != _baseUri.scheme || uri.host != _baseUri.host) {
      return false;
    }
    if (uri.hasPort != _baseUri.hasPort) {
      return false;
    }
    if (uri.hasPort && uri.port != _baseUri.port) {
      return false;
    }

    final currentPath = _normalizePath(uri.path);
    final homePath = _normalizePath(_baseUri.path);
    return currentPath == homePath;
  }

  String _normalizePath(String path) {
    if (path.isEmpty || path == '/') {
      return '/';
    }
    return path.endsWith('/') && path.length > 1
        ? path.substring(0, path.length - 1)
        : path;
  }
}
