import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/pages/topic_detail_page/widgets/reading_viewport.dart';
import 'package:shuiyuanapp/services/topic_reading_session.dart';

void main() {
  testWidgets('仅同步实际可见楼层；覆盖、后台和非活动面板不累计', (tester) async {
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    var visible = <int>{3};
    final batches = <Map<int, int>>[];
    final session = TopicReadingSession(
      account: () => 1,
      visible: () => visible,
      now: tester.binding.clock.now,
      send: (ms, floors) async {
        batches.add(floors);
        return true;
      },
      onRead: (_) {},
    );
    final nav = GlobalKey<NavigatorState>();
    final active = ValueNotifier(false);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        home: ValueListenableBuilder<bool>(
          valueListenable: active,
          builder: (_, value, _) => ReadingViewport(
            session: session,
            active: value,
            onActive: () {},
            child: const SizedBox(),
          ),
        ),
      ),
    );
    const second = Duration(seconds: 1);
    await tester.pump(second);
    expect(batches, isEmpty);
    active.value = true;
    await tester.pump();
    await tester.pump(second);
    expect(batches, [
      {3: 1000},
    ]);
    visible = {42};
    await tester.pump(second);
    await tester.pump(second);
    nav.currentState!.push(
      MaterialPageRoute<void>(builder: (_) => const SizedBox()),
    );
    await tester.pump();
    await tester.pumpAndSettle();
    expect(batches.last, {42: 1000});
    final count = batches.length;
    await tester.pump(const Duration(minutes: 1));
    expect(batches.length, count);
    nav.currentState!.pop();
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    final beforePause = batches.length;
    await tester.pump(const Duration(minutes: 1));
    expect(batches.length, beforePause);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(second);
    expect(batches.last, {42: 1000});
    await tester.pumpWidget(const SizedBox());
    active.dispose();
  });

  testWidgets('标记未读等待在途请求且不再回写本地，登出后不发旧进度', (tester) async {
    final response = Completer<bool>();
    int? account = 1;
    var sent = 0;
    final updated = <int>{};
    final session = TopicReadingSession(
      account: () => account,
      visible: () => {7},
      now: tester.binding.clock.now,
      send: (_, _) {
        sent++;
        return response.future;
      },
      onRead: updated.addAll,
    );
    session.start();
    await tester.pump(const Duration(seconds: 2));
    var abandoned = false;
    unawaited(session.abandon().then((_) => abandoned = true));
    expect(abandoned, isFalse);
    response.complete(true);
    await tester.pump();
    expect(abandoned, isTrue);
    expect(sent, 1);
    expect(updated, isEmpty);
    session.enable();
    session.start();
    account = null;
    await tester.pump(const Duration(seconds: 2));
    session.pause();
    expect(sent, 1);
  });
}
