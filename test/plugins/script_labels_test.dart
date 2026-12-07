import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/plugins/local_script.dart';
import 'package:shuiyuanapp/plugins/plugin_manifest.dart';
import 'package:shuiyuanapp/plugins/plugin_registry.dart';
import 'package:shuiyuanapp/plugins/script_labels.dart';

class _DelayedScript extends LocalScript {
  _DelayedScript()
    : super('', {
        'id': 'example',
        'name': '示例',
        'version': '1',
        'apiVersion': 1,
        'features': [
          {
            'id': 'label',
            'title': '用户名',
            'group': '点赞',
            'hook': 'likedUserLabel',
            'enabledByDefault': true,
          },
        ],
      }, {});
  final pending = <Completer<List<String>>>[];
  @override
  Future<List<String>> render(
    ScriptFeature f,
    List<Map<String, dynamic>> rows, {
    bool Function()? current,
  }) {
    final completer = Completer<List<String>>();
    pending.add(completer);
    return completer.future;
  }
}

void main() {
  testWidgets('已打开的楼层响应启停；停用后丢弃进行中的旧标签', (tester) async {
    final p = _DelayedScript();
    PluginRegistry.register(p);
    addTearDown(PluginRegistry.clearInstalledPlugins);
    await tester.pumpWidget(
      MaterialApp(
        home: ScriptLabels(
          hook: PluginHook.likedUserLabel,
          rows: const [
            {'username': 'alice'},
          ],
          builder: (labels) => Text(labels.join()),
        ),
      ),
    );
    p.pending.single.complete(['alice']);
    await tester.pumpAndSettle();
    expect(find.text('alice'), findsOneWidget);
    PluginRegistry.setEnabled(p.id, false);
    await tester.pump();
    expect(find.text('alice'), findsNothing);
    PluginRegistry.setEnabled(p.id, true);
    await tester.pump();
    PluginRegistry.setEnabled(p.id, false);
    p.pending.last.complete(['旧结果']);
    await tester.pumpAndSettle();
    expect(find.text('旧结果'), findsNothing);
  });
}
