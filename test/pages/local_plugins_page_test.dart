import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/pages/local_plugins_page.dart';
import 'package:shuiyuanapp/plugins/local_script.dart';
import 'package:shuiyuanapp/plugins/local_script_store.dart';
import 'package:shuiyuanapp/plugins/plugin_manifest.dart';

void main() {
  testWidgets('插件设置页分别保存功能开关和选项，停用不清空配置', (tester) async {
    SharedPreferences.setMockInitialValues({});
    LocalScriptStore.initialize(await SharedPreferences.getInstance());
    final p = LocalScript('', {
      'id': 'test-helper',
      'name': '测试助手',
      'version': '1',
      'apiVersion': 1,
      'features': [
        {
          'id': 'likes',
          'title': '点赞名单',
          'group': '点赞',
          'hook': 'likedUserLabel',
          'enabledByDefault': true,
        },
        {
          'id': 'retorts',
          'title': '贴表情名单',
          'group': '表情',
          'hook': 'retortUsersLabel',
          'enabledByDefault': true,
          'options': [
            {'id': 'separator', 'title': '分隔符', 'defaultValue': '；'},
          ],
        },
      ],
    }, {});
    await LocalScriptStore.install(p);
    addTearDown(() => LocalScriptStore.remove(p));
    await tester.pumpWidget(const MaterialApp(home: LocalPluginsPage()));
    await tester.tap(find.text('测试助手'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('点赞名单'));
    await tester.pumpAndSettle();
    expect(LocalScript.active(PluginHook.likedUserLabel), isEmpty);
    expect(LocalScript.active(PluginHook.retortUsersLabel), hasLength(1));
    await tester.ensureVisible(find.text('分隔符'));
    await tester.tap(find.text('分隔符'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), ' / ');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(find.text(' / '), findsOneWidget);
    await tester.ensureVisible(find.text('测试助手'));
    final master = find
        .descendant(
          of: find.byType(ExpansionTile),
          matching: find.byType(Switch),
        )
        .first;
    await tester.tap(master);
    await tester.pumpAndSettle();
    expect(LocalScript.active(PluginHook.retortUsersLabel), isEmpty);
    expect(
      LocalScriptStore.items.single.settings['retorts']!['separator'],
      ' / ',
    );
  });
}
