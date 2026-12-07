import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/l10n/app_localizations.dart';
import 'package:shuiyuanapp/models/emoji.dart';
import 'package:shuiyuanapp/models/topic.dart';
import 'package:shuiyuanapp/models/user.dart';
import 'package:shuiyuanapp/providers/discourse_providers.dart';
import 'package:shuiyuanapp/providers/theme_provider.dart';
import 'package:shuiyuanapp/services/discourse/discourse_service.dart';
import 'package:shuiyuanapp/services/local_notification_service.dart';
import 'package:shuiyuanapp/widgets/post/post_item/widgets/post_footer_section/post_footer_section.dart';

class _SignedIn extends CurrentUserNotifier {
  @override
  Future<User?> build() async => User(id: 1, username: 'me', trustLevel: 1);
}

void main() {
  testWidgets('楼层笑脸可打开站点表情面板、贴上并单独撤回；爱心保持原计数', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final methods = <String>[];
    final stub = InterceptorsWrapper(
      onRequest: (r, h) {
        methods.add('${r.method} ${r.path}');
        h.resolve(
          Response(
            requestOptions: r,
            statusCode: 200,
            data: {
              'retorts': [
                if (r.method == 'PUT')
                  {
                    'emoji': 'wave',
                    'usernames': ['me'],
                  },
              ],
              'my_retorts': [
                if (r.method == 'PUT') {'emoji': 'wave'},
              ],
            },
          ),
        );
      },
    );
    final dio = DiscourseService().dio;
    dio.interceptors.insert(0, stub);
    addTearDown(() => dio.interceptors.remove(stub));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith(_SignedIn.new),
          sharedPreferencesProvider.overrideWithValue(prefs),
          emojiGroupsProvider.overrideWith(
            (ref) => Stream.value({
              'custom': [Emoji(name: 'wave', group: 'custom', url: '')],
            }),
          ),
        ],
        child: TranslationProvider(
          child: MaterialApp(
            navigatorKey: navigatorKey,
            home: Scaffold(
              body: PostFooterSection(
                post: Post.fromJson({
                  'id': 42,
                  'username': 'author',
                  'can_retort': true,
                  'actions_summary': [
                    {'id': 2, 'count': 3, 'can_act': true},
                  ],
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
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('贴表情'));
    await tester.pumpAndSettle();
    expect(methods, isEmpty);
    await tester.tap(find.byTooltip(':wave:'));
    await tester.pumpAndSettle();
    final pill = find.byWidgetPredicate(
      (widget) => widget is Semantics && widget.properties.label == 'wave 1',
    );
    expect(tester.widget<Semantics>(pill).properties.selected, true);
    expect(find.text('3'), findsOneWidget);
    await tester.tap(pill);
    await tester.pumpAndSettle();
    expect(pill, findsNothing);
    expect(find.text('3'), findsOneWidget);
    expect(methods, ['PUT /retorts/42.json', 'DELETE /retorts/42.json']);
  });
}
