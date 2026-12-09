import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/s.dart';

import '../plugins/local_script.dart';
import '../plugins/local_script_store.dart';
import '../plugins/plugin_manifest.dart';
import '../plugins/plugin_registry.dart';
import '../plugins/script_engine.dart';
import '../widgets/user/post_signature_plugin_settings.dart';

class LocalPluginsPage extends StatefulWidget {
  const LocalPluginsPage({super.key});
  @override
  State<LocalPluginsPage> createState() => _LocalPluginsPageState();
}

class _LocalPluginsPageState extends State<LocalPluginsPage> {
  bool busy = false;
  Future<void> _run(Future<void> Function() task) async {
    if (busy) return;
    setState(() => busy = true);
    try {
      await task();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e is FormatException ? e.message : '操作失败，请检查插件文件或运行环境。',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<bool> _confirm(String title, String detail, String action) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(title),
          scrollable: true,
          content: Text(detail),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(action),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _install([String? bundledPlugin]) async {
    String source;
    if (bundledPlugin != null) {
      source = await rootBundle.loadString('assets/plugins/$bundledPlugin.js');
    } else {
      final selection = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['js'],
        withReadStream: true,
        withData: false,
      );
      if (selection == null) return;
      final file = selection.files.single;
      if (file.size > ScriptEngine.maxBytes || file.readStream == null) {
        throw const FormatException('需要 128 KiB 以内的 JS 文件。');
      }
      final data = BytesBuilder(copy: false);
      await for (final chunk in file.readStream!) {
        if (data.length + chunk.length > ScriptEngine.maxBytes) {
          throw const FormatException('文件过大。');
        }
        data.add(chunk);
      }
      source = utf8.decode(data.takeBytes());
    }
    final p = await LocalScriptStore.inspect(source);
    final old = LocalScriptStore.items
        .where((item) => item.id == p.id)
        .firstOrNull;
    final topicIds = p.features.values.map((f) => f.topicId).nonNulls.toSet();
    final reads = topicIds.isEmpty
        ? ''
        : '\n会读取话题 ${topicIds.join('、')} 的可见正文段落和发帖时间（不含私信）。';
    final stats = p.manifest.hooks.contains(PluginHook.profileMenuAction)
        ? '\n手动统计时，App 每批读取本账号最多 30 条发言的贴表情数据。'
        : '';
    final signature = p.manifest.hooks.contains(PluginHook.postSignature)
        ? '\n签名默认关闭；你为当前账号开启后，才会追加到公开发言的正文。'
        : '';
    if (!mounted ||
        !await _confirm(
          old == null ? '启用「${p.manifest.name}」？' : '更新「${p.manifest.name}」？',
          '${old == null ? p.manifest.version : '${old.manifest.version} → ${p.manifest.version}（保留配置和启停状态）'}\n${p.features.values.map((f) => f.title).join('、')}\n\n插件可使用对应位置的点赞数和用户名。$reads$stats$signature 不开放网络或账号凭据。',
          old == null ? '安装并启用' : '替换脚本',
        )) {
      return;
    }
    await LocalScriptStore.install(p, replace: old != null);
  }

  Future<String?> _input(
    String title,
    String initial, {
    bool multiline = false,
    bool integer = false,
  }) async {
    var value = initial;
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          initialValue: initial,
          autofocus: true,
          maxLines: multiline ? 6 : 1,
          keyboardType: integer ? TextInputType.number : null,
          onChanged: (s) => value = s,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, value),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  Future<void> _set(LocalScript p, ScriptFeature f, String key, Object value) =>
      LocalScriptStore.configure(p, {
        ...p.settings,
        f.id: {...p.settings[f.id]!, key: value},
      });

  Widget _card(LocalScript p) {
    final enabled = LocalScriptStore.enabled(p.id);
    return Card(
      key: ValueKey(p.id),
      child: ExpansionTile(
        title: Text(p.manifest.name),
        subtitle: Text('v${p.manifest.version}'),
        leading: Switch(
          value: enabled,
          onChanged: (on) => _run(() => LocalScriptStore.toggle(p, on)),
        ),
        children: [
          for (final group
              in p.features.values.map((f) => f.group).toSet()) ...[
            ListTile(
              dense: true,
              title: Text(group, style: Theme.of(context).textTheme.titleSmall),
            ),
            for (final f in p.features.values.where(
              (f) => f.group == group,
            )) ...[
              SwitchListTile(
                title: Text(f.title),
                value: p.settings[f.id]!['enabled'] as bool,
                onChanged: enabled
                    ? (on) => _run(() => _set(p, f, 'enabled', on))
                    : null,
              ),
              if (f.hook == PluginHook.postSignature && enabled && p.settings[f.id]!['enabled'] == true)
                Consumer(builder: (context, ref, _) => ListTile(
                  title: Text(context.l10n.preferences_postSignature),
                  onTap: () => showPostSignaturePluginSettings(context, ref),
                )),
              for (final opt in f.options.values)
                if (enabled && p.settings[f.id]!['enabled'] == true)
                  if (opt.initial is bool)
                    SwitchListTile(
                      contentPadding: const EdgeInsets.only(
                        left: 32,
                        right: 16,
                      ),
                      title: Text(opt.title),
                      value: p.settings[f.id]![opt.id] as bool,
                      onChanged: (on) => _run(() => _set(p, f, opt.id, on)),
                    )
                  else
                    ListTile(
                      contentPadding: const EdgeInsets.only(
                        left: 32,
                        right: 16,
                      ),
                      title: Text(opt.title),
                      subtitle: Text('${p.settings[f.id]![opt.id]}'),
                      onTap: () => _run(() async {
                        final s = await _input(
                          opt.title,
                          '${p.settings[f.id]![opt.id]}',
                          integer: opt.initial is int,
                        );
                        if (s == null) return;
                        await _set(
                          p,
                          f,
                          opt.id,
                          opt.initial is int ? int.parse(s) : s,
                        );
                      }),
                    ),
            ],
          ],
          Wrap(
            children: [
              TextButton(
                child: const Text('复制配置'),
                onPressed: () => _run(() async {
                  await Clipboard.setData(
                    ClipboardData(text: jsonEncode(p.settings)),
                  );
                  if (mounted) {
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('已复制配置')));
                  }
                }),
              ),
              TextButton(
                child: const Text('导入配置'),
                onPressed: () => _run(() async {
                  final s = await _input('粘贴配置 JSON', '', multiline: true);
                  if (s == null) return;
                  final data = jsonDecode(s);
                  if (data is! Map) {
                    throw const FormatException('配置必须是 JSON 对象。');
                  }
                  await LocalScriptStore.configure(p, data);
                }),
              ),
              TextButton(
                child: const Text('恢复默认'),
                onPressed: () => _run(() async {
                  if (await _confirm('恢复默认设置？', p.manifest.name, '恢复')) {
                    await LocalScriptStore.configure(p, {});
                  }
                }),
              ),
              TextButton(
                child: const Text('卸载'),
                onPressed: () => _run(() async {
                  if (await _confirm('卸载插件？', '将移除脚本及本机配置。', '卸载')) {
                    await LocalScriptStore.remove(p);
                  }
                }),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('本地插件')),
    body: AbsorbPointer(
      absorbing: busy,
      child: ListenableBuilder(
        listenable: PluginRegistry.changes,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Wrap(
              spacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () => _run(_install),
                  icon: const Icon(Icons.file_open_outlined),
                  label: const Text('导入 JS 插件'),
                ),
                OutlinedButton(
                  onPressed: () => _run(() => _install('shuiyuan-helper')),
                  child: Text(
                    LocalScriptStore.items.any((p) => p.id == 'shuiyuan-helper')
                        ? '重新导入水源助手示例'
                        : '安装水源助手示例',
                  ),
                ),
                OutlinedButton(
                  onPressed: () => _run(() => _install('received-retort-stats')),
                  child: Text(LocalScriptStore.items.any((p) => p.id == 'received-retort-stats')
                      ? '重新导入被贴表情统计' : '安装被贴表情统计'),
                ),
                OutlinedButton(
                  onPressed: () => _run(() => _install('shuiyuan-post-signature')),
                  child: Text(LocalScriptStore.items.any((p) => p.id == 'shuiyuan-post-signature')
                      ? '重新导入发帖签名档' : '安装发帖签名档'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final p in LocalScriptStore.items) _card(p),
          ],
        ),
      ),
    ),
  );
}
