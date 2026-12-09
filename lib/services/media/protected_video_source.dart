import 'package:dio/dio.dart';

import '../../config/site_config.dart';
import '../network/discourse_dio.dart';
import '../network/flux_request_spec.dart';

class ProtectedVideoSource {
  ProtectedVideoSource({Dio? client}) : _client = client;

  static final instance = ProtectedVideoSource();
  Dio? _client;

  static bool contains(Uri uri) =>
      SiteConfig.isLoginReturnUri(uri) &&
      (uri.path.startsWith('/secure-uploads/') ||
          uri.path.startsWith('/secure-media-uploads/'));

  /// 仅在水源原站验证权限；播放器只接收短期对象存储地址，不接收 Cookie。
  Future<Uri> resolve(Uri source) async {
    if (!contains(source)) return source;
    final client = _client ??= DiscourseDio.create(
      enableRetry: false,
      enableNetworkLog: false,
    );
    final result = await client.headUri<void>(
      source,
      options: Options(
        followRedirects: false,
        validateStatus: (status) => status == 302 || status == 307,
        extra: const {
          FluxRequestKeys.skipRedirect: true,
          FluxRequestKeys.isSilent: true,
        },
      ),
    );
    final destination = Uri.tryParse(result.headers.value('location') ?? '');
    if (destination == null ||
        destination.scheme != 'https' ||
        destination.authority != SiteConfig.mediaHost) {
      throw StateError('水源未返回可信的媒体地址');
    }
    return destination;
  }
}
