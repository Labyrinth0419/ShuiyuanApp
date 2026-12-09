import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

import '../../utils/shuiyuan_onebox.dart';
import '../network/bilibili_dns.dart';

const bilibiliPlaybackUserAgent = 'ShuiyuanApp playback';

// 与水源会话隔离；不会继承 Cookie、认证、Referer 或重试拦截器。
final _guest = withBilibiliDns(
  Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 5),
    ),
  ),
);

typedef BilibiliPart = ({int number, int cid, String title});

final class BilibiliPlayback {
  const BilibiliPlayback._(
    this._videos,
    this._audio,
    this.qualities,
    this.initialQuality,
    this.part,
    this.parts,
  );

  final BilibiliPart part;
  final List<BilibiliPart> parts;

  final Map<int, String> _videos;
  final String _audio;
  final List<int> qualities;
  final int initialQuality;

  /// 用 mpv 的独立媒体流语法同时打开视频与音频，不把视频轨当成完整视频。
  String mediaUri(int quality, {String Function(String)? route}) {
    String quote(String original) {
      final url = route?.call(original) ?? original;
      return '%${utf8.encode(url).length}%$url';
    }

    return 'edl://${quote(_videos[quality]!)};!new_stream;${quote(_audio)}';
  }
}

Future<BilibiliPlayback?> loadBilibiliPlayback(Uri page, CancelToken cancel) =>
    fetchBilibiliPlayback(page, _guest, cancel);

/// 仅解析普通公开视频；接口拒绝或缺少完整音画时回退官方播放器。
Future<BilibiliPlayback?> fetchBilibiliPlayback(
  Uri page,
  Dio client,
  CancelToken cancel, {
  DateTime Function()? now,
}) async {
  final video = oneboxVideoFor(page.toString());
  if (video == null || video.provider != 'bilibili') return null;
  final part = int.tryParse(video.page.queryParameters['p'] ?? '') ?? 1;
  final id = video.id;
  final isBv = id.startsWith('BV');
  final value = isBv ? id : id.substring(2);

  Future<Map?> get(String path, [Map<String, String>? query]) async {
    final response = await client.getUri<Object?>(
      Uri.https('api.bilibili.com', path, query),
      options: Options(
        followRedirects: false,
        headers: const {'User-Agent': bilibiliPlaybackUserAgent},
        responseType: ResponseType.json,
      ),
      cancelToken: cancel,
    );
    return response.statusCode == 200 && response.data is Map
        ? response.data as Map
        : null;
  }

  try {
    final [nav, list] = await Future.wait([
      get('/x/web-interface/nav'),
      get('/x/player/pagelist', {isBv ? 'bvid' : 'aid': value}),
    ]);
    // nav 的 -101 表示游客；它仍会返回公开的 WBI 签名素材。
    if (nav?['code'] != -101 && nav?['code'] != 0) return null;
    final keys = _map(_map(nav?['data'])?['wbi_img']);
    final img = _keyName(keys?['img_url']);
    final sub = _keyName(keys?['sub_url']);
    final parts = list?['data'];
    if (img == null || sub == null || list?['code'] != 0 || parts is! List) {
      return null;
    }
    final selections = <BilibiliPart>[
      for (final entry in parts)
        if (entry case {
          'page': final int number,
          'cid': final int cid,
        } when number > 0 && cid > 0)
          (number: number, cid: cid, title: '${entry['part'] ?? ''}'.trim()),
    ];
    final current = selections.where((item) => item.number == part).firstOrNull;
    if (current == null) return null;

    final wts = (now ?? DateTime.now)().millisecondsSinceEpoch ~/ 1000;
    final params = {
      isBv ? 'bvid' : 'avid': value,
      'cid': '${current.cid}',
      'fnval': '16',
      'qn': '32',
      'wts': '$wts',
    };
    final publicKey = img + sub;
    final mixin = _keyOrder.map((i) => publicKey[i]).join();
    final query = Uri(queryParameters: params).query;
    params['w_rid'] = md5.convert(utf8.encode(query + mixin)).toString();
    final play = await get('/x/player/wbi/playurl', params);
    final data = _map(play?['data']);
    if (play?['code'] != 0 ||
        data == null ||
        data['is_preview'] == 1 ||
        data['is_preview'] == true) {
      return null;
    }
    return _parseDash(data, current, selections);
  } on DioException {
    return null;
  } on FormatException {
    return null;
  }
}

// WBI 的参数仅包含已校验的数字和视频 ID，并按键名插入。
const _keyOrder = [
  46,
  47,
  18,
  2,
  53,
  8,
  23,
  32,
  15,
  50,
  10,
  31,
  58,
  3,
  45,
  35,
  27,
  43,
  5,
  49,
  33,
  9,
  42,
  19,
  29,
  28,
  14,
  39,
  12,
  38,
  41,
  13,
];

String? _keyName(Object? value) {
  final uri = value is String ? Uri.tryParse(value) : null;
  final name = uri?.pathSegments.lastOrNull?.split('.').first;
  return name != null && RegExp(r'^[A-Za-z0-9]{32}$').hasMatch(name)
      ? name
      : null;
}

Map? _map(Object? value) => value is Map ? value : null;

BilibiliPlayback? _parseDash(
  Map data,
  BilibiliPart part,
  List<BilibiliPart> parts,
) {
  final dash = _map(data['dash']);
  final video = dash?['video'];
  final audio = dash?['audio'];
  if (video is! List || audio is! List) return null;
  final videos = <int, String>{};
  final avc = <int>{};
  for (final track in video.whereType<Map>()) {
    final id = track['id'];
    final url = _trackUrl(track);
    if (id is! int || id <= 0 || url == null) continue;
    final codec = track['codecs'];
    final isAvc = codec is String && codec.startsWith('avc1');
    if ((isAvc && avc.add(id)) || !videos.containsKey(id)) videos[id] = url;
  }
  String? audioUrl;
  for (final track in audio.whereType<Map>()) {
    final url = _trackUrl(track);
    if (url == null) continue;
    audioUrl ??= url;
    final codec = track['codecs'];
    if (codec is String && codec.startsWith('mp4a')) {
      audioUrl = url;
      break;
    }
  }
  if (videos.isEmpty || audioUrl == null) return null;
  final qualities = videos.keys.toList()..sort((a, b) => b.compareTo(a));
  final selected = data['quality'];
  return BilibiliPlayback._(
    videos,
    audioUrl,
    List.unmodifiable(qualities),
    selected is int && videos.containsKey(selected)
        ? selected
        : qualities.first,
    part,
    List.unmodifiable(parts),
  );
}

String? _trackUrl(Map track) {
  final backup = track['backupUrl'] ?? track['backup_url'];
  return [
    track['baseUrl'] ?? track['base_url'],
    if (backup is List) ...backup,
  ].whereType<String>().where((url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.port == 443 &&
        uri.userInfo.isEmpty &&
        (uri.host.endsWith('.bilivideo.com') ||
            uri.host.endsWith('.bilivideo.cn'));
  }).firstOrNull;
}
