import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/models/topic.dart';
import 'package:shuiyuanapp/l10n/app_localizations.dart';
import 'package:shuiyuanapp/services/local_notification_service.dart';
import 'package:shuiyuanapp/utils/time_utils.dart';
import 'package:shuiyuanapp/navigation/nav_action_bus.dart';
import 'package:shuiyuanapp/providers/theme_provider.dart';
import 'package:shuiyuanapp/widgets/layout/adaptive_navigation.dart';
import 'package:shuiyuanapp/widgets/topic/painted_topic_card.dart';
import 'package:shuiyuanapp/widgets/topic/topic_card_layout.dart';
import 'package:shuiyuanapp/widgets/topic/topic_item_builder.dart';
import 'package:shuiyuanapp/widgets/topic/topic_list_edge_fade.dart';

void main() {
  testWidgets('同侧滚动复用导航图标，跨越阈值才切换，回顶可恢复', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: AdaptiveNavigationRail(
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              destinations: const [
                AdaptiveDestination(
                  id: 'home',
                  label: '首页',
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    final progress = container.read(navScrollProgressProvider('home').notifier);
    final switcher = find.ancestor(
      of: find.byKey(const ValueKey('nav-default')),
      matching: find.byType(AnimatedSwitcher),
    );
    await tester.pumpAndSettle();
    final before = tester.widget<AnimatedSwitcher>(switcher);
    for (var i = 1; i <= 120; i++) {
      progress.state = i * 6.0;
      await tester.pump(const Duration(milliseconds: 8));
    }
    expect(tester.widget<AnimatedSwitcher>(switcher), same(before));
    progress.state = navScrollIconThreshold;
    await tester.pumpAndSettle();
    expect(
      find.byKey(const ValueKey('nav-action-scrollToTop')),
      findsOneWidget,
    );
    progress.state = 0;
    await tester.pumpAndSettle();
    expect(switcher, findsOneWidget);
  });

  testWidgets('渐隐仅在边界或强度变化时更新，深滚复用渐变', (tester) async {
    final header = ValueNotifier<double>(32);
    final scroll = ScrollController();
    addTearDown(header.dispose);
    addTearDown(scroll.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Stack(
            children: [
              ListView(
                controller: scroll,
                children: const [SizedBox(height: 3000)],
              ),
              TopicListEdgeFade(
                header: header,
                seamFor: (_) => header.value,
                scrollController: scroll,
                topInset: 32,
              ),
            ],
          ),
        ),
      ),
    );
    final fade = find.descendant(
      of: find.byType(TopicListEdgeFade),
      matching: find.byType(DecoratedBox),
    );
    double alpha() =>
        ((tester.widget<DecoratedBox>(fade).decoration as BoxDecoration)
                    .gradient
                as LinearGradient)
            .colors
            .first
            .a;
    expect(fade, findsNothing);
    scroll.jumpTo(4);
    await tester.pump();
    expect(alpha(), closeTo(0.5, 0.001));
    scroll.jumpTo(100);
    await tester.pump();
    final solid = tester.widget<DecoratedBox>(fade);
    expect(alpha(), 1);
    for (var i = 1; i <= 120; i++) {
      scroll.jumpTo(100 + i * 4.0);
      await tester.pump();
    }
    expect(tester.widget<DecoratedBox>(fade), same(solid));
    header.value = 16;
    await tester.pump();
    expect(tester.getTopLeft(fade).dy, 16);
    scroll.jumpTo(0);
    await tester.pump();
    expect(fade, findsNothing);
  });

  testWidgets('时间文案不变时不重排，文案变更时更新排版和语义', (tester) async {
    final savedLocale = LocaleSettings.currentLocale;
    LocaleSettings.setLocaleSync(AppLocale.zh);
    addTearDown(() => LocaleSettings.setLocaleSync(savedLocale));
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(navigatorKey: navigatorKey, home: const SizedBox()),
      ),
    );
    final source = DateTime.now().subtract(const Duration(hours: 4));
    final layout = TopicCardLayout.obtain(
      identity: 'time-test',
      topic: Topic(
        id: 8032,
        title: '标题',
        slug: 't',
        postsCount: 2,
        replyCount: 1,
        views: 10,
        likeCount: 2,
        categoryId: '1',
        lastPostedAt: source,
      ),
      width: 334,
      theme: Theme.of(navigatorKey.currentContext!),
      category: null,
      emojiUrlOf: (_) => '',
    );
    final n = TopicCardLayout.layoutBuildCount;
    expect(
      layout.semanticsLabel,
      contains(TimeUtils.formatRelativeTime(source)),
    );
    layout.refreshTime();
    expect(TopicCardLayout.layoutBuildCount, n);
    await tester.runAsync(() => LocaleSettings.setLocale(AppLocale.en));
    await tester.pump();
    layout.refreshTime();
    expect(
      layout.semanticsLabel,
      contains(TimeUtils.formatRelativeTime(source)),
    );
    expect(TopicCardLayout.layoutBuildCount, n + 1);
    layout.refreshTime();
    expect(TopicCardLayout.layoutBuildCount, n + 1);
  });

  testWidgets('双栏卡片复用实宽预排结果，改变栏宽时只排一次', (tester) async {
    final topic = Topic(
      id: 8031,
      title: '双栏列表中的中文标题',
      slug: 'test',
      postsCount: 2,
      replyCount: 1,
      views: 10,
      likeCount: 2,
      categoryId: '1',
    );
    TopicCardLayout.evictAll();
    addTearDown(TopicCardLayout.evictAll);
    Future<void> check(double width) async {
      final before = TopicCardLayout.layoutBuildCount;
      late TopicCardLayout prewarmed;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: Builder(
                  builder: (context) {
                    prewarmed = obtainTopicItemLayout(
                      context: context,
                      topic: topic,
                      layoutWidth: width,
                    );
                    return buildTopicItem(
                      context: context,
                      topic: topic,
                      layoutWidth: width,
                      isSelected: false,
                      onTap: () {},
                      enableLongPress: false,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      final card = tester.widget<PaintedTopicCard>(
        find.byType(PaintedTopicCard),
      );
      expect(card.layout, same(prewarmed));
      expect(card.layout.layoutWidth, width);
      expect(TopicCardLayout.layoutBuildCount - before, 1);
    }

    await check(334);
    await check(460);
  });
}
