import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/services/media/bilibili_guest_features.dart';

void main() {
  test('公开弹幕按时间排序，只保留普通滚动和固定文字', () {
    final entries = parseBilibiliDanmaku(
      '''<?xml version="1.0" encoding="UTF-8"?>
      <i><d p="2.5,4,25">底部</d><d p="3,7,25">高级弹幕</d>
      <d p="1,1,25"> &lt;文字&gt; &amp; 弹幕 </d><d p="0,5">顶部</d>
      <d p="Infinity,1">无效时间</d><d p="2,1">  </d></i>''',
    );
    expect(entries, [
      (time: 0.0, mode: 5, text: '顶部'),
      (time: 1.0, mode: 1, text: '<文字> & 弹幕'),
      (time: 2.5, mode: 4, text: '底部'),
    ]);
  });

  test('读取公共弹幕接口返回的原始 deflate', () {
    final compressed = ZLibEncoder(
      raw: true,
    ).convert(utf8.encode('<i><d p="1,1">弹幕</d></i>'));
    expect(decodeBilibiliDanmaku((compressed, true)).single.text, '弹幕');
  });

  test('字幕只接收 B 站 HTTPS，VTT 不把文字解释成标签', () {
    final tracks = parseBilibiliSubtitles([
      {
        'lan_doc': '中文',
        'subtitle_url': '//aisubtitle.hdslb.com/bfs/subtitle/example.json',
      },
      {'lan_doc': '外站', 'subtitle_url': 'https://hdslb.com.other.example/x'},
      {'lan_doc': '不安全', 'subtitle_url': 'http://www.bilibili.com/path'},
    ]);
    expect(tracks.single.name, '中文');
    expect(tracks.single.uri.scheme, 'https');
    final data = toBilibiliWebVtt([
      {'from': 1.25, 'to': 2, 'content': '<hello>\n & world'},
      {'from': -1, 'to': 3, 'content': '坏时间'},
    ]);
    expect(
      data,
      'WEBVTT\n\n00:00:01.250 --> 00:00:02.000\n&lt;hello&gt; &amp; world\n\n',
    );
    expect(toBilibiliWebVtt([]), isNull);
  });
}
