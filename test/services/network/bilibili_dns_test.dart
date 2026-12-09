import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/services/network/bilibili_dns.dart';
import 'package:shuiyuanapp/services/network/bilibili_webview_dns.dart';

void main() {
  test('只匹配 B 站域名及其真实子域', () {
    for (final host in [
      'bilibili.com',
      'API.BILIBILI.COM.',
      'i0.hdslb.com',
      'upos.example.bilivideo.com',
      'upos.example.bilivideo.cn',
      'b23.tv',
    ]) {
      expect(isBilibiliHost(host), isTrue, reason: host);
    }
    for (final host in [
      'shuiyuan.sjtu.edu.cn',
      'youtube.com',
      'fakebilibili.com',
      'bilibili.com.example.com',
      '127.0.0.1',
      'dns.alidns.com',
    ]) {
      expect(isBilibiliHost(host), isFalse, reason: host);
    }
    expect(isBilibiliWebUrl('https://www.bilibili.com/video/av123'), isTrue);
    expect(
      isBilibiliWebUrl('https://bilibili.com@other.example/video'),
      isFalse,
    );
    expect(
      isBilibiliWebUrl('https://other.example/?url=https://bilibili.com'),
      isFalse,
    );
  });

  test('DoH 只接受查询类型的公网 IP，保留 TTL', () {
    final answer = {
      'Status': 0,
      'Answer': [
        {'type': 5, 'data': 'edge.bilivideo.com.', 'TTL': 60},
        {'type': 1, 'data': '223.5.5.5', 'TTL': 30},
        {'type': 1, 'data': '127.0.0.1', 'TTL': 30},
        {'type': 1, 'data': '192.168.10.2', 'TTL': 30},
        {'type': 1, 'data': 'not-an-ip', 'TTL': 30},
        {'type': 28, 'data': '2400:3200::1', 'TTL': 15},
        {'type': 28, 'data': '::ffff:10.0.0.1', 'TTL': 15},
        {'type': 28, 'data': 'fd00::1', 'TTL': 15},
      ],
    };
    expect(parseBilibiliDnsAnswer(answer, 1).map((r) => (r.$1.address, r.$2)), [
      ('223.5.5.5', 30),
    ]);
    expect(parseBilibiliDnsAnswer(answer, 28).map((r) => r.$2), [15]);
    expect(parseBilibiliDnsAnswer({...answer, 'Status': 3}, 1), isEmpty);
  });

  test('本地代理拒绝非 B 站和非 443 CONNECT，媒体临时路径释放后作废', () async {
    final dns = BilibiliDns();
    addTearDown(dns.close);
    final endpoint = await dns.proxyEndpoint();
    expect(endpoint.host, '127.0.0.1');
    Future<String> tunnel(String authority) async {
      final socket = await Socket.connect(endpoint.host, endpoint.port);
      try {
        socket.write(
          'CONNECT $authority HTTP/1.1\r\nHost: $authority\r\nConnection: close\r\n\r\n',
        );
        return String.fromCharCodes(
          await socket.expand((chunk) => chunk).toList(),
        );
      } finally {
        socket.destroy();
      }
    }

    for (final host in [
      'bilibili.com.example.org:443',
      'www.bilibili.com:80',
    ]) {
      expect(await tunnel(host), startsWith('HTTP/1.1 403'));
    }
    // Dart 的 HTTP 解析器也可能在处理 CONNECT 时直接拒绝字面 IP。
    expect(
      await tunnel('127.0.0.1:443'),
      anyOf(isEmpty, startsWith('HTTP/1.1 403')),
    );
    final relay = await dns.openMediaRelay(
      referer: 'https://www.bilibili.com/',
      userAgent: 'test',
    );
    expect(() => relay.serve('https://localhost/a.m4s'), throwsArgumentError);
    const source = 'https://upos.example.bilivideo.com/audio.m4s?sig=example';
    final local = Uri.parse(relay.serve(source));
    expect(local.origin, endpoint.origin);
    expect(local.toString(), isNot(contains('sig=')));
    relay.close();
    final client = HttpClient()..findProxy = (_) => 'DIRECT';
    addTearDown(() => client.close(force: true));
    final response = await (await client.getUrl(local)).close();
    expect(response.statusCode, HttpStatus.forbidden);
    await response.drain<void>();
  });
}
