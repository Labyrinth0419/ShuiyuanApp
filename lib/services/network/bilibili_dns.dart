import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:flutter/foundation.dart';

const bilibiliDomains = [
  'bilibili.com',
  'bilibili.tv',
  'bilibili.cn',
  'biliapi.net',
  'biliapi.com',
  'bilivideo.com',
  'bilivideo.cn',
  'hdslb.com',
  'b23.tv',
];

bool isBilibiliHost(String host) {
  host = host.toLowerCase();
  if (host.endsWith('.')) host = host.substring(0, host.length - 1);
  return bilibiliDomains.any(
    (domain) => host == domain || host.endsWith('.$domain'),
  );
}

/// 保留请求域名、SNI 和 TLS 证书校验，只替换 TCP 连接的 DNS 结果。
Dio withBilibiliDns(Dio dio) {
  if (kIsWeb) return dio;
  dio.httpClientAdapter = IOHttpClientAdapter(
    createHttpClient: BilibiliDns.instance._httpClient,
  );
  return dio;
}

class BilibiliDns {
  BilibiliDns({HttpClient? dnsClient}) : _dns = dnsClient;

  static final instance = BilibiliDns();
  HttpClient? _dns;
  // 普通站内请求也会装配适配器，不应因此提前创建 DoH 客户端。
  HttpClient get _dnsClient => _dns ??= (HttpClient()
    ..connectionTimeout = const Duration(seconds: 4)
    ..findProxy = (_) => 'DIRECT');
  final _answers = <String, (DateTime, List<InternetAddress>)>{};
  final _inFlight = <String, Future<List<InternetAddress>>>{};
  Future<HttpServer>? _listener;
  late final _mediaClient = _httpClient()
    ..connectionTimeout = const Duration(seconds: 9);
  final _media = <String, ({Uri uri, String referer, String userAgent})>{};

  HttpClient _httpClient() => HttpClient()
    ..idleTimeout = const Duration(seconds: 3)
    ..findProxy = ((uri) => isBilibiliHost(uri.host)
        ? 'DIRECT'
        : HttpClient.findProxyFromEnvironment(uri))
    ..connectionFactory = (uri, proxyHost, proxyPort) async {
      if (proxyHost != null) return Socket.startConnect(proxyHost, proxyPort!);
      final secure = uri.scheme == 'https';
      if (!isBilibiliHost(uri.host)) {
        return secure
            ? SecureSocket.startConnect(uri.host, uri.port)
            : Socket.startConnect(uri.host, uri.port);
      }
      final task = await startConnect(uri.host, uri.port);
      if (!secure) return task;
      // 自定义 connectionFactory 必须自己做直连的 TLS 握手。
      return ConnectionTask.fromSocket(
        task.socket.then(
          (socket) => SecureSocket.secure(socket, host: uri.host),
        ),
        task.cancel,
      );
    };

  Future<List<InternetAddress>> resolve(String host) async {
    if (!isBilibiliHost(host)) throw const SocketException('不支持的 DNS 域名');
    host = host.toLowerCase();
    final cached = _answers[host];
    if (cached != null && DateTime.now().isBefore(cached.$1)) return cached.$2;
    return _inFlight.putIfAbsent(host, () async {
      try {
        final answers = await Future.wait([_query(host, 1), _query(host, 28)]);
        final records = answers.expand((answer) => answer).toList();
        if (records.isEmpty) throw const SocketException('阿里云 DNS 没有返回可用地址');
        final ttl = records
            .map((r) => r.$2)
            .reduce((a, b) => a < b ? a : b)
            .clamp(0, 300);
        final addresses = records
            .map((r) => r.$1)
            .toSet()
            .toList(growable: false);
        _answers.removeWhere(
          (_, answer) => !DateTime.now().isBefore(answer.$1),
        );
        _answers[host] = (
          DateTime.now().add(Duration(seconds: ttl)),
          addresses,
        );
        return addresses;
      } finally {
        _inFlight.remove(host);
      }
    });
  }

  Future<List<(InternetAddress, int)>> _query(String host, int type) async {
    final uri = Uri.https('223.5.5.5', '/resolve', {
      'name': host,
      'type': '$type',
    });
    try {
      return await (() async {
        final request = await _dnsClient.getUrl(uri);
        request.followRedirects = false;
        request.headers.set(HttpHeaders.acceptHeader, 'application/dns-json');
        final response = await request.close();
        final text = await utf8.decoder.bind(response).join();
        if (response.statusCode != HttpStatus.ok) {
          return <(InternetAddress, int)>[];
        }
        return parseBilibiliDnsAnswer(jsonDecode(text), type);
      })().timeout(const Duration(seconds: 5));
    } on IOException {
      return [];
    } on TimeoutException {
      return [];
    } on FormatException {
      return [];
    }
  }

  Future<ConnectionTask<Socket>> startConnect(String host, int port) async {
    final addresses = await resolve(host);
    // 用 IP 建 TCP，调用方仍持有原域名；取消时中止当前尝试。
    ConnectionTask<Socket>? active;
    var cancelled = false;
    Future<Socket> connect() async {
      for (final address in addresses) {
        if (cancelled) break;
        try {
          final task = active = await Socket.startConnect(address, port);
          if (cancelled) {
            task.cancel();
            (await task.socket).destroy();
            break;
          }
          return await task.socket.timeout(
            const Duration(seconds: 2),
            onTimeout: () {
              task.cancel();
              throw const SocketException('B 站连接超时');
            },
          );
        } on SocketException {
          continue;
        }
      }
      throw const SocketException('无法连接阿里云 DNS 返回的 B 站地址');
    }

    return ConnectionTask.fromSocket(connect(), () {
      cancelled = true;
      active?.cancel();
    });
  }

  Future<Uri> proxyEndpoint() async {
    final server = await (_listener ??= _bind());
    return Uri(scheme: 'http', host: '127.0.0.1', port: server.port);
  }

  Future<BilibiliMediaRelay> openMediaRelay({
    required String referer,
    required String userAgent,
  }) async =>
      BilibiliMediaRelay._(this, await proxyEndpoint(), referer, userAgent);

  @visibleForTesting
  Future<void> close() async {
    await (await _listener)?.close(force: true);
    _dns?.close(force: true);
    _mediaClient.close(force: true);
  }

  Future<HttpServer> _bind() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      try {
        await _handle(request, server.port);
      } on IOException {
        // WebView 或播放器可能在收到应答之前关闭请求。
      }
    });
    return server;
  }

  Future<void> _handle(HttpRequest request, int port) async {
    final response = request.response;
    if (request.method == 'GET' && request.uri.toString() == '/bilibili.pac') {
      response.headers.contentType = ContentType(
        'application',
        'x-ns-proxy-autoconfig',
      );
      response.write(buildBilibiliProxyPac(port));
      await response.close();
      return;
    }
    final media = _media[request.uri.path];
    if (media != null &&
        !request.uri.hasAuthority &&
        !request.uri.hasQuery &&
        (request.method == 'GET' || request.method == 'HEAD')) {
      await _serveMedia(request, media);
      return;
    }
    if (request.method != 'CONNECT') {
      final uri = request.uri;
      if (uri.scheme == 'http' &&
          uri.port == 80 &&
          uri.userInfo.isEmpty &&
          isBilibiliHost(uri.host)) {
        await response.redirect(
          uri.replace(scheme: 'https', port: 443),
          status: HttpStatus.permanentRedirect,
        );
      } else {
        response.statusCode = HttpStatus.forbidden;
        await response.close();
      }
      return;
    }
    final target = Uri.tryParse('https://${request.uri}');
    if (target == null ||
        target.port != 443 ||
        target.userInfo.isNotEmpty ||
        target.path.isNotEmpty ||
        target.hasQuery ||
        target.hasFragment ||
        !isBilibiliHost(target.host)) {
      response.statusCode = HttpStatus.forbidden;
      await response.close();
      return;
    }
    Socket? outgoing;
    Socket? incoming;
    try {
      outgoing = await (await startConnect(target.host, 443)).socket;
      incoming = await response.detachSocket(writeHeaders: false);
      incoming.write('HTTP/1.1 200 Connection Established\r\n\r\n');
      await incoming.flush();
      // 只转发 TLS 字节，不读取凭据、不终止 TLS，也不暴露签名媒体地址。
      await Future.any([
        outgoing.addStream(incoming),
        incoming.addStream(outgoing),
      ]);
    } on IOException {
      if (incoming == null) {
        response.statusCode = HttpStatus.badGateway;
        await response.close();
      }
    } finally {
      incoming?.destroy();
      outgoing?.destroy();
    }
  }

  Future<void> _serveMedia(
    HttpRequest request,
    ({Uri uri, String referer, String userAgent}) media,
  ) async {
    final response = request.response;
    late final HttpClientResponse upstream;
    try {
      upstream = await (() async {
        final outgoing = await _mediaClient.openUrl(request.method, media.uri);
        outgoing.followRedirects = false;
        outgoing.headers.set(HttpHeaders.refererHeader, media.referer);
        outgoing.headers.set(HttpHeaders.userAgentHeader, media.userAgent);
        outgoing.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
        final range = request.headers.value(HttpHeaders.rangeHeader);
        if (range != null) outgoing.headers.set(HttpHeaders.rangeHeader, range);
        return outgoing.close();
      })().timeout(const Duration(seconds: 9));
    } on IOException {
      response.statusCode = HttpStatus.badGateway;
      await response.close();
      return;
    } on TimeoutException {
      response.statusCode = HttpStatus.gatewayTimeout;
      await response.close();
      return;
    }
    // 不透传上游重定向，避免播放器离开受控 DNS 路径。
    response.statusCode = upstream.isRedirect
        ? HttpStatus.badGateway
        : upstream.statusCode;
    response.headers.set(HttpHeaders.cacheControlHeader, 'no-store');
    for (final name in [
      HttpHeaders.contentTypeHeader,
      HttpHeaders.contentRangeHeader,
      HttpHeaders.acceptRangesHeader,
    ]) {
      final value = upstream.headers.value(name);
      if (value != null) response.headers.set(name, value);
    }
    if (upstream.contentLength >= 0) {
      response.contentLength = upstream.contentLength;
    }
    await response.addStream(upstream);
    await response.close();
  }
}

/// 播放器只拿本机临时路径；上游 TLS、阿里云解析和 Range 由 Dart 处理。
class BilibiliMediaRelay {
  BilibiliMediaRelay._(
    this._dns,
    this._endpoint,
    this._referer,
    this._userAgent,
  );

  final BilibiliDns _dns;
  final Uri _endpoint;
  final String _referer;
  final String _userAgent;
  final _paths = <String, String>{};
  final _random = Random.secure();

  String serve(String url) {
    final uri = Uri.parse(url);
    if (uri.scheme != 'https' ||
        uri.port != 443 ||
        uri.userInfo.isNotEmpty ||
        !isBilibiliHost(uri.host)) {
      throw ArgumentError('不是 B 站 HTTPS 音视频源');
    }
    final path = _paths.putIfAbsent(url, () {
      final token = base64UrlEncode(
        List.generate(24, (_) => _random.nextInt(256)),
      );
      final path = '/bilibili-media/$token';
      _dns._media[path] = (uri: uri, referer: _referer, userAgent: _userAgent);
      return path;
    });
    return _endpoint.replace(path: path).toString();
  }

  void close() {
    for (final path in _paths.values) {
      _dns._media.remove(path);
    }
    _paths.clear();
  }
}

@visibleForTesting
String buildBilibiliProxyPac(int port) =>
    '''
function FindProxyForURL(url, host) {
  host = host.toLowerCase();
  if (host.endsWith('.')) host = host.slice(0, -1);
  if (${bilibiliDomains.map((d) => 'host === "$d" || dnsDomainIs(host, ".$d")').join(' ||\n      ')}) {
    return 'PROXY 127.0.0.1:$port';
  }
  return 'DIRECT';
}
''';

@visibleForTesting
List<(InternetAddress, int)> parseBilibiliDnsAnswer(Object? value, int type) {
  if (value is! Map || value['Status'] != 0 || value['Answer'] is! List) {
    return [];
  }
  final result = <(InternetAddress, int)>[];
  for (final entry in (value['Answer'] as List).whereType<Map>()) {
    final data = entry['data'];
    if (entry['type'] != type || data is! String) continue;
    final address = InternetAddress.tryParse(data);
    if (address == null || !_publicAddress(address, type)) continue;
    final ttl = entry['TTL'];
    result.add((address, ttl is int ? ttl : 0));
  }
  return result;
}

bool _publicAddress(InternetAddress address, int type) {
  final bytes = address.rawAddress;
  // 本地代理绝不连接到内网、回环、保留或 IPv4 映射地址。
  if (type == 28) return bytes.length == 16 && (bytes.first & 0xe0) == 0x20;
  if (type != 1 || bytes.length != 4) return false;
  final [a, b, _, _] = bytes;
  return a > 0 &&
      a < 224 &&
      a != 10 &&
      a != 127 &&
      !(a == 100 && b >= 64 && b < 128) &&
      !(a == 169 && b == 254) &&
      !(a == 172 && b >= 16 && b < 32) &&
      !(a == 192 && b == 168) &&
      !(a == 198 && (b == 18 || b == 19));
}
