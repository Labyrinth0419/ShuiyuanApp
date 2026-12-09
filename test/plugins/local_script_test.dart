import 'dart:ffi';
import 'dart:io';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/plugins/local_script.dart';
import 'package:shuiyuanapp/plugins/local_script_store.dart';
import 'package:shuiyuanapp/plugins/plugin_manifest.dart';
import 'package:shuiyuanapp/plugins/plugin_registry.dart';
import 'package:shuiyuanapp/widgets/post/post_item/widgets/topic_script_note.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // flutter_tester 不打包 FFI 插件的 Windows DLL，使用锁文件对应的预编译库。
  setUpAll(() async {
    if (Platform.isWindows &&
        Platform.environment['JSF_LIBRARY_PATH'] == null) {
      final file = File('.dart_tool/package_config.json');
      final config = jsonDecode(await file.readAsString());
      final pkg = (config['packages'] as List).singleWhere(
        (p) => p['name'] == 'jsf',
      );
      DynamicLibrary.open(
        file.absolute.uri
            .resolve('${pkg['rootUri']}/windows/jsf.dll')
            .toFilePath(),
      );
    }
  });
  final source = File('assets/plugins/shuiyuan-helper.js').readAsStringSync();
  test('真实 JS 导入、渲染、分项设置、禁用、重载与卸载', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    LocalScriptStore.initialize(prefs);
    final p = await LocalScriptStore.inspect(source);
    await LocalScriptStore.install(p);
    final f = p.features['show-retort-users']!;
    final rows = [
      {
        'emoji': 'wave',
        'usernames': ['a', 'b'],
      },
    ];
    final list = (await p.render(f, rows)).single as ScriptUserList;
    expect(list.usernames, ['a', 'b']);
    expect(
      (list.separator, list.expanded, list.collapsible),
      ('；', true, true),
    );
    await LocalScriptStore.configure(p, {
      'show-liked-usernames': false,
      'view-post-raw': false,
      f.id: {'separator': ' / '},
    });
    expect(LocalScript.active(PluginHook.likedUserLabel), isEmpty);
    expect(LocalScript.active(PluginHook.postMenuAction), isEmpty);
    final (next, feature) = LocalScript.active(
      PluginHook.retortUsersLabel,
    ).single;
    expect(
      ((await next.render(feature, rows)).single as ScriptUserList).separator,
      ' / ',
    );
    await LocalScriptStore.toggle(next, false);
    expect(LocalScript.active(PluginHook.retortUsersLabel), isEmpty);
    PluginRegistry.clearInstalledPlugins();
    LocalScriptStore.initialize(prefs);
    final restored = LocalScriptStore.items.single;
    expect(LocalScriptStore.enabled(restored.id), false);
    await LocalScriptStore.toggle(restored, true);
    expect(LocalScript.active(PluginHook.likedUserLabel), isEmpty);
    expect(LocalScript.active(PluginHook.postMenuAction), isEmpty);
    await LocalScriptStore.remove(restored);
    expect(LocalScriptStore.items, isEmpty);
  });
  test('拒绝未知 hook，不向本地脚本开放网络或账号桥接', () async {
    await expectLater(
      LocalScriptStore.inspect(
        source.replaceAll('likedUserLabel', 'beforeReplySubmit'),
      ),
      throwsFormatException,
    );
    final p = await LocalScriptStore.inspect(
      source.replaceFirst(
        'return username;',
        "return [typeof fetch, typeof XMLHttpRequest, typeof document, typeof sendMessage].join(',');",
      ),
    );
    expect(
      await p.render(p.features['show-liked-usernames']!, [
        {'username': 'a'},
      ]),
      ['undefined,undefined,undefined,undefined'],
    );
  });
  test('旧版文本标签仍可用；替换为新脚本保留配置和禁用状态', () async {
    SharedPreferences.setMockInitialValues({});
    LocalScriptStore.initialize(await SharedPreferences.getInstance());
    final old = await LocalScriptStore.inspect(
      '''Shuiyuan.register({apiVersion:1,id:'shuiyuan-helper',name:'旧版',version:'0.1.0',features:[{id:'show-retort-users',title:'名单',group:'表情',hook:'retortUsersLabel',enabledByDefault:true,options:[{id:'separator',title:'分隔符',defaultValue:'；'}],render({usernames},o){return usernames.join(o.separator);}}]});''',
    );
    await LocalScriptStore.install(old);
    expect(
      await old.render(old.features.values.single, [
        {
          'usernames': ['a', 'b'],
        },
      ]),
      ['a；b'],
    );
    await LocalScriptStore.configure(old, {
      'show-retort-users': {'separator': '、'},
    });
    await LocalScriptStore.toggle(old, false);
    final next = await LocalScriptStore.inspect(source);
    await LocalScriptStore.install(next, replace: true);
    expect(LocalScriptStore.enabled(old.id), false);
    expect(
      LocalScriptStore.items.single.settings['show-retort-users']!['separator'],
      '、',
    );
    expect(
      LocalScriptStore.items.single.settings['expand-who-liked']!['enabled'],
      true,
    );
    expect(
      LocalScriptStore.items.single.settings['view-post-raw']!['enabled'],
      true,
    );
    await LocalScriptStore.remove(next);
  });
  test('帖子菜单只接受预定义操作，不能替换目标或提供任意 URL', () async {
    final rows = [
      {'postId': 42, 'topicId': 7, 'postNumber': 3},
    ];
    final p = await LocalScriptStore.inspect(source);
    final feature = p.features['view-post-raw']!;
    expect(feature.enabledByDefault, true);
    expect(await p.render(feature, rows), [ScriptPostMenuAction.viewRaw]);
    final empty = await LocalScriptStore.inspect(
      source.replaceFirst("return 'viewRaw';", 'return null;'),
    );
    expect(await empty.render(empty.features[feature.id]!, rows), ['']);
    for (final result in [
      "'/raw/other-post'",
      "{action:'viewRaw',postId:999}",
    ]) {
      final invalid = await LocalScriptStore.inspect(
        source.replaceFirst("return 'viewRaw';", 'return $result;'),
      );
      await expectLater(
        invalid.render(invalid.features[feature.id]!, rows),
        throwsFormatException,
      );
    }
  });
  test('独立被贴表情插件只允许返回资料页的固定操作', () async {
    final code = File('assets/plugins/received-retort-stats.js').readAsStringSync();
    final plugin = await LocalScriptStore.inspect(code);
    expect(plugin.id, 'received-retort-stats');
    final feature = plugin.features.values.single;
    expect(await plugin.render(feature, [{}]), [ScriptProfileMenuAction.receivedRetortStats]);
    final invalid = await LocalScriptStore.inspect(code.replaceFirst(
      "'receivedRetortStats'", "{action:'receivedRetortStats',username:'other'}",
    ));
    await expectLater(invalid.render(invalid.features.values.single, [{}]), throwsFormatException);
  });
  test('签名能力只用于独立签名插件，随插件禁用而消失', () async {
    final code = File('assets/plugins/shuiyuan-post-signature.js').readAsStringSync();
    final plugin = await LocalScriptStore.inspect(code);
    PluginRegistry.register(plugin);
    addTearDown(() => PluginRegistry.unregister(plugin.id));
    expect(LocalScript.active(PluginHook.postSignature), hasLength(1));
    PluginRegistry.setEnabled(plugin.id, false);
    expect(LocalScript.active(PluginHook.postSignature), isEmpty);
    await expectLater(LocalScriptStore.inspect(code.replaceFirst('shuiyuan-post-signature', 'other')), throwsFormatException);
  });
  test('仅链接当前行中的用户名，不能把任意名字变成用户卡', () async {
    final p = await LocalScriptStore.inspect(
      source.replaceFirst(
        'return {usernames, separator:',
        "return {usernames:['other'], separator:",
      ),
    );
    await expectLater(
      p.render(p.features['show-retort-users']!, [
        {
          'usernames': ['ann'],
        },
      ]),
      throwsFormatException,
    );
  });
  test('自动展开间隔有下限，公示按中国日期计算且不解析嵌套引用或非法日期', () async {
    final p = await LocalScriptStore.inspect(source);
    final auto = p.features['expand-who-liked']!;
    p.settings[auto.id]!['expand-interval-ms'] = -10;
    expect(
      await p.render(auto, [
        {'likeCount': 3},
        {'likeCount': 0},
      ]),
      [100, ''],
    );
    final note = p.features['parse-duration-in-user-violation-announcements']!;
    expect(note.topicId, 2105);
    expect(note.enabledByDefault, false);
    final time = DateTime.utc(2024, 2, 28, 16, 5).millisecondsSinceEpoch;
    final examples = [
      '<p>处罚公示<br>时长：至 2024 年 3 月 1 日</p>',
      '<p>时长：至 2024 年 2 月 30 日</p>',
      '<blockquote><p>时长：2024年3月1日</p></blockquote><p><code>时长：2024年3月1日</code></p>',
    ];
    expect(
      await p.render(note, [
        for (final html in examples)
          {'paragraphs': noteParagraphs(html), 'createdAtMs': time},
      ]),
      ['处罚时长：1 天', '', ''],
    );
    PluginRegistry.register(p);
    try {
      p.settings[note.id]!['enabled'] = true;
      expect(LocalScript.active(PluginHook.topicPostNote, topicId: 7), isEmpty);
      expect(
        LocalScript.active(PluginHook.topicPostNote, topicId: 2105),
        hasLength(1),
      );
    } finally {
      PluginRegistry.unregister(p.id);
    }
  });
  test('无限循环被引擎中断；下一次导入不受影响', () async {
    await expectLater(
      LocalScriptStore.inspect('while(true) {}'),
      throwsFormatException,
    );
    final p = await LocalScriptStore.inspect(source);
    expect(
      await p.render(p.features['show-liked-usernames']!, [
        {'username': 'alice'},
      ]),
      ['alice'],
    );
  });
}
