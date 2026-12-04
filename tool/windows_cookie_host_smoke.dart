import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:window_manager/window_manager.dart';

/// 在两个临时 WebView2 配置目录内验证并发、隔离和释放；不使用真实站点或账号。
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SizedBox.shrink());
  await windowManager.ensureInitialized();
  final root = await Directory.systemTemp.createTemp('shuiyuan-cookie-host-');
  final envs = <WebViewEnvironment>[];
  var code = 0;
  try {
    Future<CookieManager> manager(String name) async {
      final dir = await Directory('${root.path}/$name').create();
      final env = await WebViewEnvironment.create(
        settings: WebViewEnvironmentSettings(userDataFolder: dir.path),
      );
      envs.add(env);
      return CookieManager.instance(webViewEnvironment: env);
    }

    final a = await manager('a');
    final b = await manager('b');
    final url = WebUri('https://cookie-probe.invalid/');
    const marker = 'local_probe_0';
    void check(bool ok, String phase) {
      if (!ok) throw StateError(phase);
    }

    final writes = await Future.wait([
      for (var i = 0; i < 6; i++)
        a.setCookie(
          url: url,
          name: 'local_probe_$i',
          value: 'sample',
          isSecure: true,
          isHttpOnly: true,
        ),
      b.setCookie(url: url, name: marker, value: 'separate', isSecure: true),
    ]);
    check(writes.every((ok) => ok), '并发写入');
    final cookies = await a.getCookies(url: url);
    check(
      cookies.length == 6 &&
          cookies.every((c) => c.value == 'sample' && c.isHttpOnly == true),
      '读回同一环境',
    );
    check(
      (await b.getCookie(url: url, name: marker))?.value == 'separate',
      '环境隔离',
    );
    check(await a.deleteCookie(url: url, name: marker), '删除测试值');
    check(await a.getCookie(url: url, name: marker) == null, '删除后读回');
    check(
      (await b.getCookie(url: url, name: marker))?.value == 'separate',
      '删除不跨环境',
    );

    // 已有页面的操作仍使用调用者传入的控制器；辅助操作不应关闭它。
    final page = HeadlessInAppWebView(
      webViewEnvironment: envs[1],
      initialData: InAppWebViewInitialData(data: '<html></html>'),
    );
    await page.run();
    try {
      final controller = page.webViewController!;
      check(
        (await b.getCookies(
          url: url,
          webViewController: controller,
        )).any((c) => c.name == marker && c.value == 'separate'),
        '显式控制器读取',
      );
      check(
        (await controller.evaluateJavascript(source: '1 + 1')).toString() ==
            '2',
        '显式控制器仍可用',
      );
    } finally {
      await page.dispose();
    }

    // 模拟第一次无界面读取还在创建 controller 时宿主关闭。
    final pendingManager = await manager('pending');
    final pending = pendingManager.getCookies(url: url);
    await envs.removeLast().dispose();
    check(
      (await pending.timeout(const Duration(seconds: 10))).isEmpty,
      '创建中释放',
    );
    stdout.writeln('Windows Cookie 控制器烟测通过');
  } catch (e) {
    stderr.writeln('Windows Cookie 控制器烟测失败：${e.runtimeType}');
    code = 1;
  } finally {
    for (final env in envs.reversed) {
      await env.dispose();
    }
    // WebView2 子进程退出后才释放配置目录句柄。
    for (var i = 0; i < 20; i++) {
      try {
        await root.delete(recursive: true);
        break;
      } on FileSystemException {
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
    }
  }
  if (code != 0) exit(code);
  // 走正常窗口销毁流程，不从 Dart 工作线程强制退出图形驱动。
  await windowManager.close();
}
