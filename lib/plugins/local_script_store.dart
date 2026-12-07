import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'local_script.dart';
import 'plugin_registry.dart';
import 'script_engine.dart';

/// 保存导入时的脚本快照，重启不再依赖用户选取的文件路径。
class LocalScriptStore {
  static const _key = 'local_js_plugins_v1';
  static final _items = <String, LocalScript>{};
  static final _enabled = <String>{};
  static late SharedPreferences _prefs;
  static bool _saving = false;
  static Iterable<LocalScript> get items => _items.values;
  static bool enabled(String id) => _enabled.contains(id);

  static void initialize(SharedPreferences prefs) {
    _prefs = prefs;
    for (final raw in prefs.getStringList(_key) ?? const <String>[]) {
      try {
        final data = jsonDecode(raw) as Map;
        final p = LocalScript(
          data['source'],
          data['definition'],
          data['settings'],
        );
        final on = data['enabled'] == true;
        PluginRegistry.register(p, enabled: on);
        _items[p.id] = p;
        if (on) _enabled.add(p.id);
      } catch (_) {
        // 单个损坏或不再兼容的插件不能阻止 App 启动。
      }
    }
  }

  static Future<LocalScript> inspect(String source) async {
    if (utf8.encode(source).length > ScriptEngine.maxBytes) {
      throw const FormatException('脚本不得超过 128 KiB。');
    }
    final definition = await ScriptEngine.evaluate(source, null, [], {});
    try {
      return LocalScript(source, jsonDecode(definition), {});
    } catch (_) {
      throw const FormatException('插件描述、功能或接口版本无效。');
    }
  }

  static Future<void> install(LocalScript p, {bool replace = false}) async {
    final old = _items[p.id];
    if (replace && old != null) {
      final updated = LocalScript(p.source, p.definition, old.settings);
      await _save(
        {..._items, p.id: updated},
        {..._enabled},
        () => PluginRegistry.register(
          updated,
          enabled: enabled(p.id),
          replace: true,
        ),
      );
      return;
    }
    if (PluginRegistry.installedPlugins.any((i) => i.manifest.id == p.id)) {
      throw const FormatException('插件标识已存在，请先卸载旧版。');
    }
    if (_items.length >= 16) throw const FormatException('最多安装 16 个本地插件。');
    await _save(
      {..._items, p.id: p},
      {..._enabled, p.id},
      () => PluginRegistry.register(p),
    );
  }

  static Future<void> toggle(LocalScript p, bool on) async {
    final next = {..._enabled};
    if (on) {
      next.add(p.id);
    } else {
      next.remove(p.id);
    }
    await _save({..._items}, next, () => PluginRegistry.setEnabled(p.id, on));
  }

  static Future<void> configure(LocalScript p, Map config) async {
    final updated = LocalScript(p.source, p.definition, config);
    await _save({..._items, p.id: updated}, {..._enabled}, () {
      PluginRegistry.register(updated, enabled: enabled(p.id), replace: true);
    });
  }

  static Future<void> remove(LocalScript p) => _save(
    {..._items}..remove(p.id),
    {..._enabled}..remove(p.id),
    () => PluginRegistry.unregister(p.id),
  );

  static Future<void> _save(
    Map<String, LocalScript> items,
    Set<String> enabledIds,
    void Function() publish,
  ) async {
    if (_saving) throw const FormatException('正在保存插件设置。');
    _saving = true;
    try {
      final ok = await _prefs.setStringList(_key, [
        for (final p in items.values)
          jsonEncode({
            'source': p.source,
            'definition': p.definition,
            'settings': p.settings,
            'enabled': enabledIds.contains(p.id),
          }),
      ]);
      if (!ok) throw const FormatException('无法保存插件。');
      _items
        ..clear()
        ..addAll(items);
      _enabled
        ..clear()
        ..addAll(enabledIds);
      publish();
    } finally {
      _saving = false;
    }
  }
}
