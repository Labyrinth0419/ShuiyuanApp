import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/widgets/topic/painted_topic_card.dart';

Finder findBookmarkCard(String title) => find.byWidgetPredicate(
  (widget) =>
      widget is PaintedTopicCard &&
      widget.layout.semanticsLabel.split(', ').first == title,
  description: '标题为 $title 的书签卡片',
);

void testBookmarksWidgets(
  String description,
  Future<void> Function(WidgetTester) callback,
) {
  testWidgets(description, (tester) async {
    try {
      await callback(tester);
    } finally {
      // 先卸载，再推进预热取消检查和快捷键延迟注销所用的时钟。
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 8));
    }
  });
}
