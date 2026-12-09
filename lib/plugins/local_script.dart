import 'dart:convert';

import 'plugin_manifest.dart';
import 'plugin_registry.dart';
import 'script_engine.dart';
import 'site_plugin.dart';

final _identifier = RegExp(r'^[a-z][a-z0-9_.-]{0,63}$');
String _text(dynamic value, {bool identifier = false}) {
  if (value is! String ||
      value.trim().isEmpty ||
      value.length > 128 ||
      (identifier && !_identifier.hasMatch(value))) {
    throw const FormatException('插件标识或文本无效。');
  }
  return value;
}

/// 只允许链接到当前宿主行已提供的用户，不向脚本开放任意导航。
typedef ScriptUserList = ({
  List<String> usernames,
  String separator,
  bool collapsible,
  bool expanded,
});

/// 操作只作用于宿主当前楼层，脚本不能指定请求地址或替换帖子编号。
enum ScriptPostMenuAction { viewRaw }

/// 资料页仅允许调用宿主提供的固定、自用操作。
enum ScriptProfileMenuAction { receivedRetortStats }

typedef ScriptOption = ({String id, String title, Object initial});

class ScriptFeature {
  ScriptFeature(Map json)
    : id = _text(json['id'], identifier: true),
      title = _text(json['title']),
      group = _text(json['group']),
      enabledByDefault = json['enabledByDefault'] as bool,
      topicId = json['topicId'] as int?,
      hook = PluginHook.values.byName(json['hook'] as String) {
    if (hook != PluginHook.likedUserLabel &&
        hook != PluginHook.retortUsersLabel &&
        hook != PluginHook.autoExpandLikes &&
        hook != PluginHook.topicPostNote &&
        hook != PluginHook.postMenuAction &&
        hook != PluginHook.profileMenuAction &&
        hook != PluginHook.postSignature) {
      throw const FormatException('本地脚本无权注册此接口。');
    }
    if (hook == PluginHook.topicPostNote && (topicId == null || topicId! < 1)) {
      throw const FormatException('正文注记必须声明具体话题编号。');
    }
    for (final option in json['options'] as List? ?? const []) {
      final key = _text(option['id'], identifier: true);
      final value = option['defaultValue'];
      if (key == 'enabled' ||
          options.containsKey(key) ||
          options.length >= 16 ||
          !(value is bool ||
              value is int ||
              (value is String && value.length <= 256))) {
        throw const FormatException('选项标识或默认值无效。');
      }
      options[key] = (
        id: key,
        title: _text(option['title']),
        initial: value as Object,
      );
    }
  }
  final String id, title, group;
  final bool enabledByDefault;
  final PluginHook hook;
  final int? topicId;
  final options = <String, ScriptOption>{};
}

class LocalScript extends SitePlugin {
  LocalScript(this.source, this.definition, Map config) {
    final featuresJson = definition['features'] as List;
    if (featuresJson.isEmpty || featuresJson.length > 32) {
      throw const FormatException('功能数量无效。');
    }
    for (final item in featuresJson) {
      final feature = ScriptFeature(item as Map);
      if (features.containsKey(feature.id)) {
        throw const FormatException('功能标识重复。');
      }
      features[feature.id] = feature;
    }
    manifest = PluginManifest(
      id: _text(definition['id'], identifier: true),
      name: _text(definition['name']),
      version: _text(definition['version']),
      apiVersion: definition['apiVersion'] as int,
      hooks: features.values.map((f) => f.hook).toSet(),
    );
    if (manifest.id != 'shuiyuan-post-signature' &&
        manifest.hooks.contains(PluginHook.postSignature)) {
      throw const FormatException('当前签名档声明只用于水源签名档插件。');
    }
    if (manifest.apiVersion != PluginManifest.currentApiVersion) {
      throw const FormatException('插件接口版本不兼容。');
    }
    settings = validateConfig(config);
  }
  @override
  String get id => manifest.id;
  @override
  late final PluginManifest manifest;
  final String source;
  final Map<String, dynamic> definition;
  final features = <String, ScriptFeature>{};
  late final Map<String, Map<String, dynamic>> settings;

  Map<String, Map<String, dynamic>> validateConfig(Map config) {
    final result = <String, Map<String, dynamic>>{};
    for (final feature in features.values) {
      final values = config[feature.id];
      final opts = values is Map ? values : const {};
      final enabled = values is bool
          ? values
          : opts['enabled'] ?? feature.enabledByDefault;
      if (enabled is! bool) throw const FormatException('功能开关必须是布尔值。');
      result[feature.id] = {
        'enabled': enabled,
        for (final opt in feature.options.values)
          opt.id: _optionValue(opts[opt.id] ?? opt.initial, opt.initial),
      };
    }
    return result;
  }

  Object _optionValue(dynamic value, Object initial) {
    if ((initial is bool && value is bool) ||
        (initial is int && value is int) ||
        (initial is String && value is String && value.length <= 256)) {
      return value as Object;
    }
    throw const FormatException('选项类型或长度无效。');
  }

  static Iterable<(LocalScript, ScriptFeature)> active(
    PluginHook hook, {
    int? topicId,
  }) sync* {
    for (final script in PluginRegistry.plugins.whereType<LocalScript>()) {
      for (final f in script.features.values) {
        if (f.hook == hook &&
            (hook != PluginHook.topicPostNote || f.topicId == topicId) &&
            script.settings[f.id]!['enabled'] == true) {
          yield (script, f);
        }
      }
    }
  }

  Future<List<Object>> render(
    ScriptFeature f,
    List<Map<String, dynamic>> rows, {
    bool Function()? current,
  }) async {
    final output = await ScriptEngine.evaluate(
      source,
      f.id,
      rows,
      settings[f.id]!,
      current: current,
    );
    if (current?.call() == false) return [];
    final results = jsonDecode(output) as List;
    if (results.length != rows.length) throw const FormatException('返回数量不符。');
    return [
      for (final (i, result) in results.indexed)
        _result(f.hook, rows[i], result),
    ];
  }

  static Object _result(PluginHook hook, Map row, dynamic value) {
    if (hook == PluginHook.profileMenuAction) {
      if (value == '') return '';
      if (value == 'receivedRetortStats') return ScriptProfileMenuAction.receivedRetortStats;
      throw const FormatException('不支持的资料页菜单操作。');
    }
    if (hook == PluginHook.postMenuAction) {
      if (value == '') return '';
      if (value == 'viewRaw') return ScriptPostMenuAction.viewRaw;
      throw const FormatException('不支持的帖子菜单操作。');
    }
    if (value is String &&
        value.length <= 8192 &&
        (hook != PluginHook.autoExpandLikes || value.isEmpty)) {
      return value;
    }
    if (hook == PluginHook.autoExpandLikes && value is int) {
      return value.clamp(100, 60000);
    }
    if (hook == PluginHook.retortUsersLabel && value is Map) {
      final names = (value['usernames'] as List).cast<String>();
      final allowed = (row['usernames'] as List).toSet();
      if (!names.every(allowed.contains)) {
        throw const FormatException('用户名不在当前表情名单里。');
      }
      final separator = value['separator'] ?? '；';
      if (separator is! String || separator.length > 256) {
        throw const FormatException('用户名分隔符无效。');
      }
      return (
        usernames: names.toSet().toList(),
        separator: separator,
        collapsible: value['collapsible'] as bool? ?? false,
        expanded: value['expanded'] as bool? ?? true,
      );
    }
    throw const FormatException('该接口不支持此返回值。');
  }
}
