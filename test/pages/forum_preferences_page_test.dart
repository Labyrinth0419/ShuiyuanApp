import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/models/forum_preferences.dart';
import 'package:shuiyuanapp/pages/forum_preferences_page.dart';
import 'package:shuiyuanapp/services/forum_preferences_api.dart';

class _Api extends Fake implements ForumPreferencesApi {
  @override
  String username = 'test';
  bool reject = true;
  final writes = <Map<String, dynamic>>[];
  final renamed = <String>[];
  final prefs = ForumPreferences(
    {
      'can_edit_username': true,
      'can_edit_name': true,
      'name': '旧名字',
      'can_change_tracking_preferences': true,
      'watched_tags': [
        {'name': '中文'},
      ],
      'tracked_category_ids': [3],
      'user_option': <String, dynamic>{
        'external_links_in_new_tab': false,
        'hide_presence': true,
      },
    },
    {'enable_names': true, 'tagging_enabled': true},
    {},
  );
  @override
  Future<ForumPreferences> load() async => prefs;
  @override
  Future<void> changeUsername(String newUsername) async {
    renamed.add(newUsername);
    username = newUsername;
  }

  @override
  Future<void> save(
    ForumPreferences p,
    ForumPrefSection section,
    Map<String, dynamic> edits, {
    Map<String, dynamic>? schedule,
  }) async {
    final data = p.changes(section, edits);
    writes.add(data);
    if (reject) throw const FormatException('测试：站点拒绝保存');
    p.user.addAll(data);
  }
}

void main() {
  test('仅发送启用分区、可编辑字段，显式清空跟踪规则', () {
    final p = _Api().prefs;
    expect(p.sections, isNot(contains(ForumPrefSection.chat)));
    expect(
      p.changes(ForumPrefSection.profile, {'bio_raw': '越权', 'admin': true}),
      isEmpty,
    );
    expect(
      p.changes(ForumPrefSection.interface, {
        'hide_presence': false,
        'email': 'x',
        'external_links_in_new_tab': true,
      }),
      {'external_links_in_new_tab': true},
    );
    expect(p.value('watched_tags'), '中文');
    expect(
      p.changes(ForumPrefSection.tracking, {
        'watched_tags': ' 中文，中文, 水源',
        'tracked_category_ids': <int>[],
      }),
      {
        'watched_tags': '中文,水源',
        'tracked_category_ids': [-1],
      },
    );
  });
  testWidgets('原生表单保留失败草稿，重试成功后显示服务器值', (tester) async {
    final api = _Api();
    await tester.pumpWidget(MaterialApp(home: ForumPreferencesPage(api: api)));
    await tester.pumpAndSettle();
    expect(find.text('水源账号设置'), findsOneWidget);
    await tester.tap(find.widgetWithText(ListTile, '旧名字'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '新名字');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(api.writes, isEmpty);
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('测试：站点拒绝保存'), findsOneWidget);
    expect(find.widgetWithText(ListTile, '新名字'), findsOneWidget);
    api.reject = false;
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(api.writes, [
      {'name': '新名字'},
      {'name': '新名字'},
    ]);
    expect(find.text('测试：站点拒绝保存'), findsNothing);
    await tester.tap(find.text('界面'));
    await tester.pumpAndSettle();
    expect(find.text('新标签页打开外部链接'), findsOneWidget);
    expect(find.text('对其他用户隐藏在线状态'), findsNothing);
    expect(find.text('网页端管理'), findsNothing);
  });

  testWidgets('允许修改用户名时支持二次确认并更新显示', (tester) async {
    final api = _Api();
    await tester.pumpWidget(MaterialApp(home: ForumPreferencesPage(api: api)));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, '用户名'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'NewUser');
    await tester.tap(find.text('确定'));
    await tester.pumpAndSettle();
    expect(find.text('确认修改'), findsOneWidget);
    await tester.tap(find.text('确认修改'));
    await tester.pumpAndSettle();
    expect(api.renamed, ['NewUser']);
    expect(find.widgetWithText(ListTile, '@NewUser'), findsOneWidget);
  });
}
