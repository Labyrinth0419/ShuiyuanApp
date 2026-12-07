import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:shuiyuanapp/widgets/post/post_item/widgets/like_users_disclosure.dart';

void main() {
  testWidgets('仅可见楼层错开展开；离屏取消，手动收起及停用优先', (tester) async {
    final detector = VisibilityDetectorController.instance;
    final old = detector.updateInterval;
    detector.updateInterval = Duration.zero;
    addTearDown(() => detector.updateInterval = old);
    Widget page(int? delay, {bool second = true}) => MaterialApp(
      home: Scaffold(
        body: Column(
          children: [
            for (final id in ['a', if (second) 'b'])
              LikeUsersDisclosure(
                key: ValueKey(id),
                autoDelayMs: delay,
                builder: (open, toggle) => TextButton(
                  onPressed: toggle,
                  child: Text('$id:${open ? '开' : '关'}'),
                ),
              ),
          ],
        ),
      ),
    );
    await tester.pumpWidget(page(200));
    await tester.pump();
    expect(find.text('a:关'), findsOneWidget);
    expect(find.text('b:关'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 201));
    expect(find.text('a:开'), findsOneWidget);
    expect(find.text('b:关'), findsOneWidget);
    await tester.pumpWidget(page(200, second: false));
    await tester.tap(find.text('a:开'));
    await tester.pump();
    await tester.pumpWidget(page(200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('a:关'), findsOneWidget);
    expect(find.text('b:开'), findsOneWidget);
    await tester.pumpWidget(page(null));
    await tester.pump();
    expect(find.text('b:关'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
