import 'package:flutter/foundation.dart';

/// 声明插件参与的客户端行为，不代表授予网络或凭证访问权限。
enum PluginHook {
  beforeReplySubmit,
  composerMinPostLength,
  composerCharCountWarning,
  postContent,
  linkNavigation,
  likedUserLabel,
  retortUsersLabel,
  autoExpandLikes,
  topicPostNote,
  postMenuAction,
  profileMenuAction,
  postSignature,
}

/// 插件市场可读取的版本化描述，加载方式与权限授权由后续宿主实现。
@immutable
class PluginManifest {
  static const currentApiVersion = 1;

  PluginManifest({
    required this.id,
    required this.name,
    required this.version,
    this.apiVersion = currentApiVersion,
    Set<PluginHook> hooks = const {},
  }) : hooks = Set.unmodifiable(hooks);

  final String id;
  final String name;
  final String version;
  final int apiVersion;
  final Set<PluginHook> hooks;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'version': version,
    'apiVersion': apiVersion,
    'hooks': hooks.map((hook) => hook.name).toList(),
  };

  factory PluginManifest.fromJson(Map<String, dynamic> json) {
    String text(String key) {
      final value = json[key];
      if (value is! String || value.trim().isEmpty) {
        throw FormatException('插件描述缺少有效的 $key。');
      }
      return value;
    }

    final rawHooks = json['hooks'] ?? const [];
    if (rawHooks is! List) throw const FormatException('hooks 必须是列表。');
    final hooks = <PluginHook>{};
    for (final name in rawHooks) {
      final hook = PluginHook.values
          .where((value) => value.name == name)
          .firstOrNull;
      if (hook == null) throw const FormatException('插件声明了未知 hook。');
      hooks.add(hook);
    }
    final api = json['apiVersion'] ?? currentApiVersion;
    if (api is! int) throw const FormatException('apiVersion 必须是整数。');
    return PluginManifest(
      id: text('id'),
      name: text('name'),
      version: text('version'),
      apiVersion: api,
      hooks: hooks,
    );
  }
}

/// 可供设置页或市场适配器展示的插件状态快照。
@immutable
class RegisteredPlugin {
  const RegisteredPlugin({required this.manifest, required this.enabled});

  final PluginManifest manifest;
  final bool enabled;
}
