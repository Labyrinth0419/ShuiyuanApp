import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/l10n/app_localizations.dart';
import 'package:shuiyuanapp/models/category.dart';
import 'package:shuiyuanapp/models/topic.dart';
import 'package:shuiyuanapp/pages/bookmarks/bookmarks_models.dart';
import 'package:shuiyuanapp/pages/topic_detail_page/topic_detail_page.dart';
import 'package:shuiyuanapp/pages/topic_detail_page/widgets/topic_more_topics.dart';
import 'package:shuiyuanapp/providers/category_provider.dart';
import 'package:shuiyuanapp/providers/theme_provider.dart';
import 'package:shuiyuanapp/services/local_notification_service.dart';

class _RouteObserver extends NavigatorObserver {
  Route<dynamic>? current;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      current = route;
}

void main() {
  testWidgets('建议话题在前且默认展开，未读优先并保留组内顺序', (tester) async {
    SharedPreferences.setMockInitialValues({
      'pref_show_suggested_topics': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final observer = _RouteObserver();
    final scheme = ColorScheme.fromSeed(seedColor: Colors.teal);
    final detail = TopicDetail.fromJson({
      'id': 42,
      'title': '示例',
      'slug': 'example',
      'posts_count': 1,
      'post_stream': {'posts': [], 'stream': []},
      'category_id': 1,
      'suggested_topics': [
        {
          'id': 1,
          'title': '已读建议',
          'last_read_post_number': 6,
          'highest_post_number': 6,
        },
        {'id': 3, 'title': '从未打开的建议', 'unseen': true},
        {
          'id': 2,
          'title': '未读建议甲',
          'unread_posts': 1,
          'last_read_post_number': 6,
          'highest_post_number': 9,
        },
      ],
      'related_topics': [
        {'id': 4, 'title': '另一组话题'},
      ],
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          suggestedUnreadTopicsProvider.overrideWith(
            (ref, topicId) async => throw StateError('模拟补位接口不可用'),
          ),
          categoryMapProvider.overrideWith(
            (ref) => const AsyncValue.data(<int, Category>{}),
          ),
        ],
        child: TranslationProvider(
          child: MaterialApp(
            navigatorKey: navigatorKey,
            navigatorObservers: [observer],
            theme: ThemeData(colorScheme: scheme),
            home: Scaffold(body: MoreTopicsSection(detail: detail)),
          ),
        ),
      ),
    );
    expect(
      tester.getTopLeft(find.text('建议话题')).dx,
      lessThan(tester.getTopLeft(find.text('相关话题')).dx),
    );
    expect(find.text('另一组话题'), findsNothing);
    final badge = tester.widget<Badge>(find.byType(Badge));
    expect(badge.backgroundColor, scheme.primary);
    expect(badge.textColor, scheme.onPrimary);
    expect(
      tester.getTopLeft(find.text('未读建议甲')).dy,
      lessThan(tester.getTopLeft(find.text('从未打开的建议')).dy),
    );
    expect(
      tester.getTopLeft(find.text('从未打开的建议')).dy,
      lessThan(tester.getTopLeft(find.text('已读建议')).dy),
    );
    await tester.tap(find.text('相关话题'));
    await tester.pump();
    expect(find.text('另一组话题'), findsOneWidget);
    expect(find.text('已读建议'), findsNothing);

    await tester.tap(find.text('建议话题'));
    await tester.pump();
    await tester.tap(find.text('未读建议甲'));
    final route = observer.current! as MaterialPageRoute;
    final page = route.builder(navigatorKey.currentContext!) as TopicDetailPage;
    expect(page.topicId, 2);
    expect(page.scrollToPostNumber, 7);
    navigatorKey.currentState!.pop();
  });

  testWidgets('补位去重、排除当前话题，最多显示五条且不影响相关话题', (tester) async {
    SharedPreferences.setMockInitialValues({
      'pref_show_suggested_topics': true,
    });
    final prefs = await SharedPreferences.getInstance();
    final pending = Completer<List<Topic>>();
    final detail = TopicDetail.fromJson({
      'id': 42,
      'title': '当前话题',
      'post_stream': {'posts': [], 'stream': []},
      'suggested_topics': [
        {'id': 5, 'title': '从未打开', 'unseen': true},
        {'id': 6, 'title': '已读建议'},
        {'id': 7, 'title': '已有未读', 'unread_posts': 2},
      ],
      'related_topics': [
        {'id': 90, 'title': '第一条相关'},
        {'id': 91, 'title': '第二条相关', 'unread_posts': 3},
      ],
    });
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          categoryMapProvider.overrideWith(
            (ref) => const AsyncValue.data(<int, Category>{}),
          ),
          suggestedUnreadTopicsProvider.overrideWith((ref, topicId) {
            expect(topicId, 42);
            return pending.future;
          }),
        ],
        child: TranslationProvider(
          child: MaterialApp(
            home: Scaffold(body: MoreTopicsSection(detail: detail)),
          ),
        ),
      ),
    );
    expect(find.text('从未打开'), findsOneWidget);
    pending.complete([
      for (final (id, name) in [
        (42, '不得补回当前话题'),
        (7, '不得重复已有未读'),
        (20, '补位甲'),
        (20, '不得重复补位'),
        (21, '补位乙'),
        (22, '补位丙'),
        (23, '补位丁'),
        (24, '不得超出五条'),
      ])
        Topic.fromJson({'id': id, 'title': name, 'unread_posts': 2}),
    ]);
    await tester.pumpAndSettle();
    final titles = ['已有未读', '补位甲', '补位乙', '补位丙', '补位丁'];
    final positions = [
      for (final title in titles) tester.getTopLeft(find.text(title)).dy,
    ];
    expect(positions, orderedEquals([...positions]..sort()));
    for (final hidden in [
      '从未打开',
      '已读建议',
      '不得补回当前话题',
      '不得重复已有未读',
      '不得重复补位',
      '不得超出五条',
    ]) {
      expect(find.text(hidden), findsNothing);
    }
    await tester.tap(find.text('相关话题'));
    await tester.pump();
    expect(find.text('已有未读'), findsNothing);
    expect(
      tester.getTopLeft(find.text('第一条相关')).dy,
      lessThan(tester.getTopLeft(find.text('第二条相关')).dy),
    );
  });

  test('列表统一从首条未读开始，未打开时从头，全部已读停在末楼', () {
    int? firstUnread(int? last, {int? highest, int? count}) => Topic.fromJson({
      'id': 1,
      'last_read_post_number': last,
      'highest_post_number': highest,
      'posts_count': count,
    }).firstUnreadPostNumber;
    expect(firstUnread(3, highest: 10), 4);
    expect(firstUnread(10, highest: 10), 10);
    expect(firstUnread(null, highest: 10), isNull);
    expect(firstUnread(7, count: 10), 8);
    expect(firstUnread(7, count: 5), 8);
  });

  test('书签已有明确楼层优先，否则复用首条未读规则', () {
    final json = {
      'id': 42,
      'last_read_post_number': 6,
      'highest_post_number': 10,
    };
    expect(resolveBookmarkScrollToPostNumber(Topic.fromJson(json)), 7);
    expect(
      resolveBookmarkScrollToPostNumber(
        Topic.fromJson({...json, '_bookmarked_post_number': 3}),
      ),
      3,
    );
  });
}
