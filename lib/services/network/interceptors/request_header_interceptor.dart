import 'package:dio/dio.dart';

import '../../../constants.dart';
import '../../../config/site_config.dart';
import '../../log/log_writer.dart';
import '../../discourse/discourse_service.dart';
import '../../forum_activity.dart';
import '../cookie/csrf_token_service.dart';
import '../flux_request_spec.dart';

/// 请求头拦截器
/// 负责设置 User-Agent 和 CSRF Token
/// CSRF 策略对齐 Discourse 官方前端：POST 前 token 为空则先从 /session/csrf 获取
class RequestHeaderInterceptor extends Interceptor {
  RequestHeaderInterceptor(this._cookieSync);

  final CsrfTokenService _cookieSync;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // 1. 设置 User-Agent
    options.headers['User-Agent'] = await AppConstants.getUserAgent();

    // 认证跳转和附件 CDN 不属于论坛，不能沿用论坛的 CSRF 头。
    options.headers.remove('Discourse-Present');
    if (!SiteConfig.isLoginReturnUri(options.uri)) {
      options.headers.removeWhere((name, _) => name.toLowerCase() == 'x-csrf-token');
      handler.next(options);
      return;
    }

    // 3. 设置 CSRF Token（未登录时无法获取，跳过）
    final skipCsrf = options.spec.skipCsrf;
    if (!skipCsrf) {
      // 非 GET 请求且 token 为空时，先从 /session/csrf 获取
      // 对齐 Discourse 前端: if (type !== "GET" && !csrfToken) { updateCsrfToken() }
      final method = options.method.toUpperCase();
      if (method != 'GET' &&
          (_cookieSync.csrfToken == null || _cookieSync.csrfToken!.isEmpty)) {
        await _cookieSync.updateCsrfToken();
      }

      final csrf = _cookieSync.csrfToken;
      if (method != 'GET' && (csrf == null || csrf.isEmpty)) {
        options.headers.remove('X-CSRF-Token');
        LogWriter.instance.write({
          'timestamp': DateTime.now().toIso8601String(),
          'level': 'warning',
          'type': 'request',
          'event': 'csrf_unavailable_before_request',
          'message': 'POST 前无法取得 CSRF token，已取消请求以避免 BAD CSRF',
          'method': options.method,
          'url': options.uri.toString(),
          'isSilent': options.spec.isSilent,
        });
        handler.reject(
          DioException(
            requestOptions: options,
            type: DioExceptionType.cancel,
            error:
                'CSRF token unavailable before ${options.method} ${options.uri.path}',
          ),
          true,
        );
        return;
      }
      if (csrf != null && csrf.isNotEmpty) {
        options.headers['X-CSRF-Token'] = csrf;
      } else {
        options.headers.remove('X-CSRF-Token');
      }
    }

    // 排队或等待 CSRF 期间开关可能已关闭；不再发送已排队的可选统计。
    final activity = options.extra[ForumActivity.requestKey];
    if (activity is ForumActivity && (!activity.enabled || !DiscourseService().isAuthenticated ||
        (activity == ForumActivity.typing && !DiscourseService().allowsPresence))) {
      handler.reject(DioException(requestOptions: options, type: DioExceptionType.cancel), true);
      return;
    }

    // 4. API 请求（XHR）设置 Origin、Referer 和 Sec-Fetch-* 头
    if (options.headers['X-Requested-With'] == 'XMLHttpRequest') {
      if (ForumPresence.online && DiscourseService().isAuthenticated &&
          DiscourseService().allowsPresence) {
        options.headers['Discourse-Present'] = 'true';
      }
      options.headers['Origin'] = AppConstants.baseUrl;
      options.headers['Referer'] = '${AppConstants.baseUrl}/';
    }

    handler.next(options);
  }
}
