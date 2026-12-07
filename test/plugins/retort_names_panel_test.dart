import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/widgets/post/post_item/widgets/retort_names_panel.dart';

void main() {
  testWidgets('点击各自用户名、分隔符和原按钮不会互相触发，折叠保留原按钮', (tester) async {
    String? opened;
    int toggles = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: RetortNamesPanel(
            results: const [
              [
                (
                  usernames: ['ann', 'anna'],
                  separator: ' / ',
                  collapsible: true,
                  expanded: false,
                ),
              ],
            ],
            pills: [
              TextButton(onPressed: () => toggles++, child: const Text('👍 2')),
            ],
            openUser: (_, name) => opened = name,
          ),
        ),
      ),
    );
    expect(find.text('anna'), findsNothing);
    await tester.tap(find.byTooltip('展开贴表情人'));
    await tester.pump();
    await tester.tap(find.text('anna'));
    expect(opened, 'anna');
    await tester.tap(find.text('ann'));
    expect(opened, 'ann');
    opened = null;
    await tester.tap(find.text(' / '));
    expect(opened, isNull);
    expect(toggles, 0);
    await tester.tap(find.byTooltip('收起贴表情人'));
    await tester.pump();
    await tester.tap(find.text('👍 2'));
    expect(toggles, 1);
    expect(opened, isNull);
  });
}
