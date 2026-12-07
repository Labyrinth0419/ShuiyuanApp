import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/l10n/app_localizations.dart';
import 'package:shuiyuanapp/models/topic.dart';
import 'package:shuiyuanapp/models/user.dart';
import 'package:shuiyuanapp/providers/discourse_providers.dart';
import 'package:shuiyuanapp/providers/theme_provider.dart';
import 'package:shuiyuanapp/services/discourse/discourse_service.dart';
import 'package:shuiyuanapp/widgets/post/post_item/widgets/post_footer_section/post_footer_section.dart';

class _SignedIn extends CurrentUserNotifier {
  @override
  Future<User?> build() async => User(id: 1, username: 'me', trustLevel: 1);
}

void main() {
  for (final own in [true, false]) {
    testWidgets(own ? '自己的灰心和计数只查看或收起名单，不会给自己点赞' : '点赞后变为实心；查看和收起名单不撤赞', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final calls = <RequestOptions>[];
      final stub = InterceptorsWrapper(
        onRequest: (r, h) {
          calls.add(r);
          h.resolve(
            Response(
              requestOptions: r,
              statusCode: 200,
              data: r.method == 'GET'
                  ? {
                      'post_action_users': [
                        {'username': 'reader', 'avatar_template': ''},
                      ],
                    }
                  : {
                      'actions_summary': [
                        if (r.method == 'POST')
                          {'id': 2, 'count': 2, 'acted': true, 'can_undo': true}
                        else
                          {'id': 2, 'count': 1, 'can_act': true},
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
          ],
          child: TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: PostFooterSection(
                  post: Post.fromJson({
                    'id': 42,
                    'username': own ? 'me' : 'other',
                    'actions_summary': [
                      {'id': 2, 'count': 1, 'can_act': !own},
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
      if (own) {
        expect(calls, isEmpty);
        await tester.tap(find.byIcon(Icons.favorite_rounded));
        await tester.pumpAndSettle();
        expect(find.byTooltip('reader'), findsOneWidget);
      } else {
        await tester.tap(find.byIcon(Icons.favorite_border_rounded));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Icon>(find.byIcon(Icons.favorite_rounded)).color,
          Colors.pinkAccent,
        );
      }
      final count = find.text(own ? '1' : '2');
      if (!own) {
        expect(calls.map((r) => r.method), ['POST']);
        await tester.tap(count);
        await tester.pumpAndSettle();
        expect(find.byTooltip('reader'), findsOneWidget);
      }
      expect(calls.last.path, '/post_action_users.json');
      expect(calls.last.queryParameters, {
        'id': 42,
        'post_action_type_id': 2,
        'page': 0,
        'limit': 30,
      });
      await tester.tap(count);
      await tester.pumpAndSettle();
      expect(find.byTooltip('reader'), findsNothing);
      expect(calls.map((r) => r.method), own ? ['GET'] : ['POST', 'GET']);
      if (!own) {
        await tester.tap(find.byIcon(Icons.favorite_rounded));
        await tester.pumpAndSettle();
        expect(find.byIcon(Icons.favorite_border_rounded), findsOneWidget);
        expect(calls.last.method, 'DELETE');
      }
    });
  }
}
