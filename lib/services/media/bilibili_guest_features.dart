import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:html/parser.dart' as html;

import '../../utils/shuiyuan_onebox.dart';
import '../network/bilibili_dns.dart';
import 'bilibili_playback.dart';

typedef BilibiliDanmaku = ({double time, int mode, String text});
typedef BilibiliSubtitle = ({String name, Uri uri});

final _guest = withBilibiliDns(
  Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 5),
      followRedirects: false,
      headers: const {'User-Agent': bilibiliPlaybackUserAgent},
    ),
  ),
);

Future<List<BilibiliDanmaku>> loadBilibiliDanmaku(
  int cid,
  CancelToken cancel,
) async {
  try {
    final response = await _guest.getUri<List<int>>(
      Uri.https('api.bilibili.com', '/x/v1/dm/list.so', {'oid': '$cid'}),
      options: Options(responseType: ResponseType.bytes),
      cancelToken: cancel,
    );
    final bytes = response.data;
    if (bytes == null || bytes.isEmpty) return const [];
    final rawDeflate =
        response.headers.value(HttpHeaders.contentEncodingHeader) == 'deflate';
    return compute(decodeBilibiliDanmaku, (bytes, rawDeflate));
  } on DioException {
    return const [];
  }
}

List<BilibiliDanmaku> decodeBilibiliDanmaku((List<int>, bool) payload) {
  try {
    final (data, compressed) = payload;
    // B 站这个旧接口的 deflate 是原始数据，Dart HttpClient 只自动解 gzip。
    final bytes = compressed ? ZLibDecoder(raw: true).convert(data) : data;
    return parseBilibiliDanmaku(utf8.decode(bytes));
  } on FormatException {
    return const [];
  }
}

/// 保留游客可见的滚动、顶端和底端弹幕，不解释高级弹幕指令。
List<BilibiliDanmaku> parseBilibiliDanmaku(String xml) {
  if (xml.isEmpty || xml.length > 2000000) return const [];
  final entries = <BilibiliDanmaku>[];
  for (final item in html.parseFragment(xml).querySelectorAll('d[p]')) {
    final fields = item.attributes['p']!.split(',');
    if (fields.length < 2) continue;
    final time = double.tryParse(fields[0]);
    final mode = int.tryParse(fields[1]);
    final text = item.text.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (time == null ||
        !time.isFinite ||
        time < 0 ||
        mode == null ||
        !const {1, 4, 5}.contains(mode) ||
        text.isEmpty ||
        text.length > 120) {
      continue;
    }
    entries.add((time: time, mode: mode, text: text));
    if (entries.length == 10000) break;
  }
  return entries..sort((a, b) => a.time.compareTo(b.time));
}

Future<List<BilibiliSubtitle>> loadBilibiliSubtitles(
  Uri page,
  int cid,
  CancelToken cancel,
) async {
  final video = oneboxVideoFor(page.toString());
  if (video == null || video.provider != 'bilibili') return const [];
  final id = video.id;
  try {
    final response = await _guest.getUri<Object?>(
      Uri.https('api.bilibili.com', '/x/player/v2', {
        'cid': '$cid',
        if (id.startsWith('BV')) 'bvid': id else 'aid': id.substring(2),
      }),
      cancelToken: cancel,
    );
    final body = response.data;
    if (body case {
      'code': 0,
      'data': {'subtitle': {'subtitles': final List tracks}},
    }) {
      return parseBilibiliSubtitles(tracks);
    }
  } on DioException {
    // 部分视频不向游客提供字幕。
  }
  return const [];
}

List<BilibiliSubtitle> parseBilibiliSubtitles(List tracks) => [
  for (final item in tracks)
    if (item case {
      'lan_doc': final String name,
      'subtitle_url': final String url,
    })
      if (name.trim().isNotEmpty)
        if (_subtitleUri(url) case final uri?) (name: name.trim(), uri: uri),
];

Uri? _subtitleUri(String url) {
  final uri = Uri.tryParse(url.startsWith('//') ? 'https:$url' : url);
  if (uri == null ||
      uri.scheme != 'https' ||
      uri.port != 443 ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  final host = uri.host;
  return const [
        'bilibili.com',
        'hdslb.com',
        'bilivideo.com',
        'bilivideo.cn',
      ].any((domain) => host == domain || host.endsWith('.$domain'))
      ? uri
      : null;
}

Future<String?> loadBilibiliSubtitleText(
  BilibiliSubtitle track,
  CancelToken cancel,
) async {
  if (_subtitleUri(track.uri.toString()) == null) return null;
  try {
    final response = await _guest.getUri<Object?>(
      track.uri,
      cancelToken: cancel,
    );
    final payload = response.data;
    if (payload case {'body': final List cues}) return toBilibiliWebVtt(cues);
  } on DioException {
    return null;
  }
  return null;
}

String? toBilibiliWebVtt(List cues) {
  final out = StringBuffer('WEBVTT\n\n');
  var valid = false;
  for (final item in cues.take(10000)) {
    if (item case {
      'from': final num start,
      'to': final num end,
      'content': final String content,
    }) {
      final text = content.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (!start.isFinite ||
          !end.isFinite ||
          start < 0 ||
          end <= start ||
          end > 86400 ||
          ((end * 1000).round() <= (start * 1000).round()) ||
          text.isEmpty) {
        continue;
      }
      out.writeln('${_vttTime(start)} --> ${_vttTime(end)}');
      out.writeln(
        text
            .replaceAll('&', '&amp;')
            .replaceAll('<', '&lt;')
            .replaceAll('>', '&gt;'),
      );
      out.writeln();
      valid = true;
    }
  }
  return valid ? out.toString() : null;
}

String _vttTime(num seconds) {
  final time = Duration(milliseconds: (seconds * 1000).round());
  String two(int value) => value.toString().padLeft(2, '0');
  return '${two(time.inHours)}:${two(time.inMinutes.remainder(60))}:${two(time.inSeconds.remainder(60))}.${time.inMilliseconds.remainder(1000).toString().padLeft(3, '0')}';
}
