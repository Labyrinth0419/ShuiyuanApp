import 'package:flutter/widgets.dart';

import '../config/sites/shuiyuan.dart';
import 'plugin_context.dart';
import 'plugin_manifest.dart';
import 'site_plugin.dart';

/// 按注册顺序执行 hook，单次调用使用快照，启停只影响下一次调用。
class PluginRegistry {
  PluginRegistry._();

  static final _installed = <String, SitePlugin>{};
  static final _manifests = <String, PluginManifest>{};
  static final _disabled = <String>{};
  static final _changes = ValueNotifier<int>(0);
  static List<SitePlugin>? _override;

  /// 市场或设置页可监听注册与启停变化，刷新自己的展示或数据。
  static Listenable get changes => _changes;

  static Iterable<SitePlugin> get _all => [
    ...shuiyuanCustomization.plugins,
    ..._installed.values,
  ];

  static List<SitePlugin> get plugins => List.unmodifiable(
    _override ??
        _all.where((plugin) => !_disabled.contains(plugin.id)).toList(),
  );

  static List<RegisteredPlugin> get installedPlugins => List.unmodifiable([
    for (final plugin in _all)
      RegisteredPlugin(
        manifest: _manifests[plugin.id] ?? plugin.manifest,
        enabled: !_disabled.contains(plugin.id),
      ),
  ]);

  /// 接收已由可信宿主实例化的插件，不负责下载或动态执行代码。
  static void register(
    SitePlugin plugin, {
    bool enabled = true,
    bool replace = false,
  }) {
    final manifest = plugin.manifest;
    if (manifest.id != plugin.id ||
        !RegExp(r'^[a-z][a-z0-9_.-]*$').hasMatch(manifest.id) ||
        manifest.name.trim().isEmpty ||
        manifest.version.trim().isEmpty) {
      throw ArgumentError('插件标识与描述无效。');
    }
    if (manifest.apiVersion != PluginManifest.currentApiVersion) {
      throw ArgumentError('不支持的插件 API 版本：${manifest.apiVersion}');
    }
    if (_all.any((item) => item.id == plugin.id) &&
        !(replace && _installed.containsKey(plugin.id))) {
      throw StateError('插件已注册：${plugin.id}');
    }
    _installed[plugin.id] = plugin;
    _manifests[plugin.id] = manifest;
    if (enabled) {
      _disabled.remove(plugin.id);
    } else {
      _disabled.add(plugin.id);
    }
    _changes.value++;
  }

  /// 内置插件只能停用，不能通过市场接口卸载。
  static bool unregister(String id) {
    if (_installed.remove(id) == null) return false;
    _manifests.remove(id);
    _disabled.remove(id);
    _changes.value++;
    return true;
  }

  static void setEnabled(String id, bool enabled) {
    if (!_all.any((plugin) => plugin.id == id)) {
      throw ArgumentError('未知插件：$id');
    }
    final changed = enabled ? _disabled.remove(id) : _disabled.add(id);
    if (changed) _changes.value++;
  }

  static bool _hasHook(SitePlugin plugin, PluginHook hook) =>
      (_manifests[plugin.id] ?? plugin.manifest).hooks.contains(hook);

  static List<SitePlugin> _forHook(PluginHook hook) =>
      plugins.where((plugin) => _hasHook(plugin, hook)).toList();

  static void _report(
    SitePlugin plugin,
    PluginHook hook,
    Object error,
    StackTrace stack,
  ) {
    // 插件异常可能包含用户正文，诊断只保留类型、标识及调用栈。
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: StateError(
          '插件 ${plugin.id} 的 ${hook.name} hook 失败'
          '（${error.runtimeType}）。',
        ),
        stack: stack,
        library: '水源客户端插件',
      ),
    );
  }

  static Future<bool> runBeforeReplySubmit(ReplySubmitContext context) async {
    if (!context.context.mounted) return false;
    for (final plugin in _forHook(PluginHook.beforeReplySubmit)) {
      try {
        if (!await plugin.beforeReplySubmit(context)) return false;
      } catch (error, stack) {
        _report(plugin, PluginHook.beforeReplySubmit, error, stack);
        return false;
      }
      if (!context.context.mounted) return false;
    }
    return true;
  }

  static int resolveMinPostLength(int value, ComposerMinLengthContext context) {
    var result = value;
    for (final plugin in _forHook(PluginHook.composerMinPostLength)) {
      try {
        final next = plugin.composerMinPostLength(result, context);
        if (next < 0 || next > context.maxPostLength) {
          throw RangeError('字数下限不在有效范围内。');
        }
        result = next;
      } catch (error, stack) {
        _report(plugin, PluginHook.composerMinPostLength, error, stack);
      }
    }
    return result;
  }

  static String? charCountWarning(BuildContext context) {
    for (final plugin in _forHook(PluginHook.composerCharCountWarning)) {
      try {
        final warning = plugin.composerCharCountWarning(context);
        if (warning != null && warning.isNotEmpty) return warning;
      } catch (error, stack) {
        _report(plugin, PluginHook.composerCharCountWarning, error, stack);
      }
    }
    return null;
  }

  static String transformPostContent(String html, PostContentContext context) {
    var result = html;
    for (final plugin in _forHook(PluginHook.postContent)) {
      try {
        result = plugin.transformPostContent(result, context);
      } catch (error, stack) {
        _report(plugin, PluginHook.postContent, error, stack);
      }
    }
    return result;
  }

  static Future<String?> runBeforeOpenLink(
    LinkNavigationContext context,
  ) async {
    if (!context.context.mounted) return null;
    var current = context;
    for (final plugin in _forHook(PluginHook.linkNavigation)) {
      try {
        final next = await plugin.beforeOpenLink(current);
        if (next == null || !context.context.mounted) return null;
        current = current.withUrl(next);
      } catch (error, stack) {
        _report(plugin, PluginHook.linkNavigation, error, stack);
        return null;
      }
    }
    return current.url;
  }

  @visibleForTesting
  static void overridePlugins(List<SitePlugin> plugins) {
    _override = List.unmodifiable(plugins);
  }

  @visibleForTesting
  static void resetOverride() => _override = null;

  @visibleForTesting
  static void clearInstalledPlugins() {
    _installed.clear();
    _manifests.clear();
    _disabled.clear();
    _override = null;
    _changes.value++;
  }
}
