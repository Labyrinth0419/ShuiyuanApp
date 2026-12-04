# flutter\_inappwebview\_windows

The Windows WebView2 implementation of [`flutter_inappwebview`](https://pub.dev/packages/flutter_inappwebview).

## Usage

This package is [endorsed](https://flutter.dev/docs/development/packages-and-plugins/developing-packages#endorsed-federated-plugin),
which means you can simply use `flutter_inappwebview`
normally. This package will be automatically included in your app when you do,
so you do not need to add it to your `pubspec.yaml`.

However, if you `import` this package to use any of its APIs directly, you
should add it to your `pubspec.yaml` as usual.

## 水源的 Windows 控制器复用

水源宿主在 CMake 中启用 `INAPPWEBVIEW_REUSE_COOKIE_CONTROLLER`。对显式创建的环境，没有指定页面控制器的 Cookie 操作会惰性共用一个隐藏的空白 WebView2，直到环境释放。它不导航、不缓存 Cookie 值，也不改变请求、证书或会话策略。首次创建的成本仍在；代价是使用过的环境在空闲时也可能保留浏览器进程。支持的 WebView2 版本使用低内存目标。

未启用该选项的宿主和默认环境沿用临时控制器行为。要验证隔离和关闭时序，可从水源项目根目录运行 `flutter run -d windows --profile -t tool/windows_cookie_host_smoke.dart`；测试只写临时配置目录中的虚构数据。