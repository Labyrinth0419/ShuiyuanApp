import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/services/media/bilibili_playback.dart';

const _avPage = 'https://www.bilibili.com/video/av170001?p=2';
const _bvPage = 'https://www.bilibili.com/video/BV18Syoz3ENe';
const _audio = 'https://upos.example.bilivideo.com/audio.m4s';
const _video = 'https://upos.example.bilivideo.com/video.m4s?a=1&b=2';

void main() {
  test('游客 API 对 av 的指定分 P 签名，不发送 Cookie 或登录凭据', () async {
    final requests = <RequestOptions>[];
    final client = _client(requests);
    addTearDown(client.close);
    final source = await fetchBilibiliPlayback(
      Uri.parse(_avPage),
      client,
      CancelToken(),
      now: () => DateTime.fromMillisecondsSinceEpoch(1000000),
    );
    expect(source, isNotNull);
    expect(source!.part, (number: 2, cid: 202, title: ''));
    expect(source.parts.map((part) => part.number), [1, 2]);
    final list = requests.singleWhere(
      (r) => r.uri.path == '/x/player/pagelist',
    );
    expect(list.uri.queryParameters, {'aid': '170001'});
    final play = requests.singleWhere(
      (r) => r.uri.path == '/x/player/wbi/playurl',
    );
    expect(play.uri.queryParameters, {
      'avid': '170001',
      'cid': '202',
      'fnval': '16',
      'qn': '32',
      'wts': '1000',
      'w_rid': '3e1f2ba195776953152bc4621dbaa249',
    });
    expect(requests, hasLength(3));
    for (final request in requests) {
      expect(request.uri.host, 'api.bilibili.com');
      expect(request.followRedirects, isFalse);
      expect(
        request.headers.keys.map((k) => k.toLowerCase()),
        isNot(contains(anyOf('cookie', 'authorization'))),
      );
    }
  });

  test('画质只取实际返回的轨道，并用合规 HTTPS 备用地址', () async {
    final client = _client([]);
    addTearDown(client.close);
    final source = (await fetchBilibiliPlayback(
      Uri.parse(_bvPage),
      client,
      CancelToken(),
    ))!;
    expect(source.qualities, [32, 16]);
    expect(source.initialQuality, 32);
    final video = Uri.parse(_video);
    final audio = Uri.parse(_audio);
    expect(
      source.mediaUri(32),
      'edl://%${utf8.encode(_video).length}%$video;'
      '!new_stream;%${utf8.encode(_audio).length}%$audio',
    );
  });

  test('不将 412、试看、无音轨和缺失分 P 当正常播放', () async {
    for (final fixture in ['blocked', 'preview', 'no audio', 'missing page']) {
      final requests = <RequestOptions>[];
      final client = _client(requests, fixture: fixture);
      addTearDown(client.close);
      final source = await fetchBilibiliPlayback(
        Uri.parse(_avPage),
        client,
        CancelToken(),
      );
      expect(source, isNull, reason: fixture);
      if (fixture == 'missing page') expect(requests, hasLength(2));
    }
  });

  test('不接受外站伪造链接或相对地址', () async {
    final requests = <RequestOptions>[];
    final client = _client(requests);
    addTearDown(client.close);
    for (final url in [
      'https://bilibili.com.example.org/video/av170001',
      '/video/av170001',
    ]) {
      expect(
        await fetchBilibiliPlayback(Uri.parse(url), client, CancelToken()),
        isNull,
      );
    }
    expect(requests, isEmpty);
  });
}

Dio _client(List<RequestOptions> requests, {String? fixture}) => Dio()
  ..interceptors.add(
    InterceptorsWrapper(
      onRequest: (r, handler) {
        requests.add(r);
        final path = r.uri.path;
        final payload = switch (path) {
          '/x/web-interface/nav' => {
            'code': -101,
            'data': {
              'isLogin': false,
              'wbi_img': {
                'img_url':
                    'https://i0.hdslb.com/bfs/wbi/abcdefghijklmnopqrstuvwxyz012345.png',
                'sub_url':
                    'https://i0.hdslb.com/bfs/wbi/ABCDEFGHIJKLMNOPQRSTUVWXYZ678901.png',
              },
            },
          },
          '/x/player/pagelist' => {
            'code': 0,
            'data': [
              {'page': 1, 'cid': 101},
              if (fixture != 'missing page') {'page': 2, 'cid': 202},
            ],
          },
          '/x/player/wbi/playurl' => {
            'code': 0,
            'data': {
              'accept_quality': [112, 80, 64, 32, 16],
              'quality': 64,
              if (fixture == 'preview') 'is_preview': 1,
              'dash': {
                'video': [
                  {
                    'id': 64,
                    'codecs': 'avc1.640028',
                    'baseUrl': 'http://upos.example.bilivideo.com/video.m4s',
                  },
                  {
                    'id': 32,
                    'codecs': 'av01.0',
                    'baseUrl': 'https://upos.example.bilivideo.com/av1.m4s',
                  },
                  {
                    'id': 32,
                    'codecs': 'avc1.640028',
                    'baseUrl': 'https://upos.bilivideo.com.example.org/a',
                    'backup_url': [_video],
                  },
                  {'id': 16, 'codecs': 'avc1.640028', 'base_url': _video},
                ],
                if (fixture != 'no audio')
                  'audio': [
                    {'codecs': 'mp4a.40.2', 'baseUrl': _audio},
                  ],
              },
            },
          },
          _ => fail('不应请求 $path'),
        };
        handler.resolve(
          Response(
            requestOptions: r,
            data: payload,
            statusCode: fixture == 'blocked' && path.endsWith('playurl')
                ? 412
                : 200,
          ),
        );
      },
    ),
  );
