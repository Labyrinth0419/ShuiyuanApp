import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'network/bilibili_dns.dart';

typedef VideoPreviewKey = ({String provider, String id});
typedef VideoPreview = ({String title, String? thumbnail});

// 不能复用带水源 Cookie、Referer 和重定向拦截器的 DiscourseService。
final _anonymous = withBilibiliDns(
  Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 4),
      receiveTimeout: const Duration(seconds: 5),
    ),
  ),
);

/// 仅向视频平台固定的公开接口请求元数据，不接受帖子提供的 API 或播放器地址。
Future<VideoPreview?> fetchVideoPreview(
  VideoPreviewKey key,
  Dio client,
  CancelToken cancel,
) async {
  late final Uri endpoint;
  if (key.provider == 'youtube' &&
      RegExp(r'^[A-Za-z0-9_-]{11}$').hasMatch(key.id)) {
    endpoint = Uri.https('www.youtube.com', '/oembed', {
      'url': 'https://www.youtube.com/watch?v=${key.id}',
      'format': 'json',
    });
  } else if (key.provider == 'bilibili' &&
      RegExp(r'^(BV[A-Za-z0-9]{10}|av[1-9][0-9]*)$').hasMatch(key.id)) {
    endpoint = Uri.https('api.bilibili.com', '/x/web-interface/view', {
      if (key.id.startsWith('BV'))
        'bvid': key.id
      else
        'aid': key.id.substring(2),
    });
  } else {
    return null;
  }
  try {
    final response = await client.getUri<Object?>(
      endpoint,
      cancelToken: cancel,
      options: Options(followRedirects: false, responseType: ResponseType.json),
    );
    if (response.statusCode != 200 || response.data is! Map) return null;
    final json = response.data as Map;
    if (key.provider == 'bilibili' && json['code'] != 0) return null;
    final data = key.provider == 'youtube' ? json : json['data'];
    if (data is! Map || data['title'] is! String) return null;
    final title = (data['title'] as String).trim();
    if (title.isEmpty) return null;
    final pic = data[key.provider == 'youtube' ? 'thumbnail_url' : 'pic'];
    final uri = pic is String ? Uri.tryParse(pic) : null;
    final allowed = key.provider == 'youtube'
        ? const {'i.ytimg.com', 'img.youtube.com'}
        : const {'i0.hdslb.com', 'i1.hdslb.com', 'i2.hdslb.com'};
    final thumbnail =
        uri != null &&
            {'https', 'http'}.contains(uri.scheme) &&
            uri.userInfo.isEmpty &&
            !uri.hasPort &&
            allowed.contains(uri.host)
        ? uri.replace(scheme: 'https').toString()
        : null;
    return (title: title, thumbnail: thumbnail);
  } on DioException {
    // 私有/已删除的视频、限流、网络不可达均保留本地播放卡，不重试或绕过限制。
    return null;
  }
}

final oneboxVideoPreviewProvider = FutureProvider.autoDispose
    .family<VideoPreview?, VideoPreviewKey>((ref, key) async {
      final cancel = CancelToken();
      ref.onDispose(cancel.cancel);
      final result = await fetchVideoPreview(key, _anonymous, cancel);
      if (!ref.mounted) return result;
      final link = ref.keepAlive();
      final timer = Timer(
        result == null
            ? const Duration(minutes: 1)
            : const Duration(minutes: 10),
        link.close,
      );
      ref.onDispose(timer.cancel);
      return result;
    });
