import 'package:app_icons/app_icons.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/l10n/app_localizations.dart';
import 'package:shuiyuanapp/models/topic.dart';
import 'package:shuiyuanapp/models/user.dart';
import 'package:shuiyuanapp/plugins/local_script.dart';
import 'package:shuiyuanapp/plugins/plugin_registry.dart';
import 'package:shuiyuanapp/providers/discourse_providers.dart';
import 'package:shuiyuanapp/providers/theme_provider.dart';
import 'package:shuiyuanapp/services/discourse/discourse_service.dart';
import 'package:shuiyuanapp/widgets/post/post_item/widgets/post_footer_section/post_footer_section.dart';
import 'package:shuiyuanapp/widgets/post/post_item/widgets/post_raw_sheet.dart';

class _SignedIn extends CurrentUserNotifier {
  @override
  Future<User?> build() async => User(id: 1, username: 'me', trustLevel: 1);
}

class _MenuScript extends LocalScript {
  _MenuScript({bool enabled = true, this.fail = false})
    : super(
        '',
        {
          'id': 'raw-helper-test',
          'name': '原文插件',
          'version': '1',
          'apiVersion': 1,
          'features': [
            {
              'id': 'raw',
              'title': '原文',
              'group': '帖子',
              'hook': 'postMenuAction',
              'enabledByDefault': true,
            },
          ],
        },
        {'raw': enabled},
      );

  final bool fail;
  final inputs = <Map<String, dynamic>>[];

  @override
  Future<List<Object>> render(
    ScriptFeature f,
    List<Map<String, dynamic>> rows, {
    bool Function()? current,
  }) async {
    inputs.addAll(rows);
    if (fail) throw const FormatException('脚本失败');
    return List.filled(rows.length, ScriptPostMenuAction.viewRaw);
  }
}

Widget _app(SharedPreferences prefs, {Map<String, dynamic> post = const {}}) =>
    ProviderScope(
      overrides: [
        currentUserProvider.overrideWith(_SignedIn.new),
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: PostFooterSection(
              post: Post.fromJson({
                'id': 42,
                'post_number': 3,
                'username': 'other',
                'can_edit': false,
                ...post,
              }),
              topicId: 7,
              topicHasAcceptedAnswer: false,
              padding: EdgeInsets.zero,
              onReply: null,
              onEdit: null,
              onShareAsImage: null,
              onRefreshPost: null,
              onJumpToPost: null,
              onSolutionChanged: null,
            ),
          ),
        ),
      ),
    );

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    PluginRegistry.clearInstalledPlugins();
  });
  tearDown(PluginRegistry.clearInstalledPlugins);

  testWidgets('真实楼层菜单按需取原文，功能和插件启停立即生效，不要求编辑权限', (tester) async {
    final p = _MenuScript();
    PluginRegistry.register(p);
    final requests = <RequestOptions>[];
    const raw = '  **原文**\n\n';
    final stub = InterceptorsWrapper(
      onRequest: (r, handler) {
        requests.add(r);
        handler.resolve(
          Response(requestOptions: r, statusCode: 200, data: {'raw': raw}),
        );
      },
    );
    final dio = DiscourseService().dio;
    dio.interceptors.insert(0, stub);
    addTearDown(() => dio.interceptors.remove(stub));
    await tester.pumpWidget(_app(await SharedPreferences.getInstance()));
    await tester.pumpAndSettle();
    expect(p.inputs, isEmpty);
    expect(requests, isEmpty);

    await tester.tap(find.byIcon(Symbols.more_horiz_rounded));
    await tester.pumpAndSettle();
    expect(p.inputs, [
      {'postId': 42, 'topicId': 7, 'postNumber': 3},
    ]);
    expect(find.text('查看帖子源代码'), findsOneWidget);
    expect(requests, isEmpty);

    PluginRegistry.setEnabled(p.id, false);
    await tester.pumpAndSettle();
    expect(find.text('查看帖子源代码'), findsNothing);
    expect(find.byIcon(Symbols.share_rounded), findsOneWidget);
    PluginRegistry.setEnabled(p.id, true);
    await tester.pumpAndSettle();
    expect(find.text('查看帖子源代码'), findsOneWidget);
    PluginRegistry.register(_MenuScript(enabled: false), replace: true);
    await tester.pumpAndSettle();
    expect(find.text('查看帖子源代码'), findsNothing);
    PluginRegistry.register(p, replace: true);
    await tester.pumpAndSettle();
    expect(requests, isEmpty);

    await tester.tap(find.text('查看帖子源代码'));
    await tester.pumpAndSettle();
    expect(find.byType(PostRawSheet), findsOneWidget);
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      raw,
    );
    expect(requests.map((r) => (r.method, r.path)), [
      ('GET', '/posts/42.json'),
    ]);
    expect(
      p.inputs.every((row) => row.length == 3 && !row.containsKey('raw')),
      true,
    );
    await tester.tap(find.byIcon(Symbols.close_rounded));
    await tester.pumpAndSettle();
    expect(find.byType(PostRawSheet), findsNothing);
    expect(find.byType(PostFooterSection), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('脚本失败不影响原有菜单', (tester) async {
    PluginRegistry.register(_MenuScript(fail: true));
    await tester.pumpWidget(_app(await SharedPreferences.getInstance()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Symbols.more_horiz_rounded));
    await tester.pumpAndSettle();
    expect(find.text('查看帖子源代码'), findsNothing);
    expect(find.byIcon(Symbols.share_rounded), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final (label, post) in [
    ('隐藏', <String, dynamic>{'hidden': true}),
    ('删除', <String, dynamic>{'deleted_at': '2025-01-01T00:00:00Z'}),
  ]) {
    testWidgets('$label楼层不运行菜单脚本、不提供原文入口', (tester) async {
      final p = _MenuScript();
      PluginRegistry.register(p);
      await tester.pumpWidget(
        _app(await SharedPreferences.getInstance(), post: post),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Symbols.more_horiz_rounded));
      await tester.pumpAndSettle();
      expect(p.inputs, isEmpty);
      expect(find.text('查看帖子源代码'), findsNothing);
    });
  }
}
