import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/l10n/app_localizations.dart';
import 'package:shuiyuanapp/widgets/post/post_item/widgets/post_raw_sheet.dart';

Widget _app(Future<String?> Function() loadRaw) => TranslationProvider(
  child: MaterialApp(
    home: Scaffold(body: PostRawSheet(postNumber: 3, loadRaw: loadRaw)),
  ),
);

Finder get _copyButton => find.byWidgetPredicate(
  (widget) => widget is IconButton && widget.tooltip == '复制全部',
);

void main() {
  testWidgets('长原文保留空白和 HTML 文本，复制全部不截断，重建不重复请求', (tester) async {
    await tester.binding.setSurfaceSize(const Size(360, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final pending = Completer<String?>();
    final lines = List.filled(200, '长原文 **不渲染** 🐱  \n').join();
    final raw = '  # 标题\n\n<script>示例</script> &amp;\n```\n\t代码\n```\n$lines';
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    int calls = 0;
    Future<String?> load() {
      calls++;
      return pending.future;
    }

    await tester.pumpWidget(_app(load));
    expect(calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<IconButton>(_copyButton).onPressed, isNull);
    pending.complete(raw);
    await tester.pumpAndSettle();
    expect(
      tester.widget<SelectableText>(find.byType(SelectableText)).data,
      raw,
    );
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('复制全部'));
    await tester.pumpAndSettle();
    expect(copied, raw);
    await tester.binding.setSurfaceSize(const Size(1000, 700));
    await tester.pumpWidget(_app(load));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('缺少原文和读取异常显示失败，手动重试可显示空原文', (tester) async {
    int calls = 0;
    await tester.pumpWidget(
      _app(() async {
        calls++;
        if (calls == 1) return null;
        if (calls == 2) throw StateError('读取失败');
        return '';
      }),
    );
    await tester.pumpAndSettle();
    for (int attempt = 1; attempt <= 2; attempt++) {
      expect(calls, attempt);
      expect(find.text('无法获取原文，可能没有访问权限或请求失败。'), findsOneWidget);
      expect(tester.widget<IconButton>(_copyButton).onPressed, isNull);
      await tester.tap(find.text('重试'));
      await tester.pumpAndSettle();
    }
    expect(calls, 3);
    expect(find.text('原文为空。'), findsOneWidget);
    expect(find.text('重试'), findsNothing);
    expect(tester.widget<IconButton>(_copyButton).onPressed, isNotNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('关闭面板后迟到的请求失败不再更新界面', (tester) async {
    final pending = Completer<String?>();
    await tester.pumpWidget(_app(() => pending.future));
    await tester.pumpWidget(const SizedBox.shrink());
    pending.completeError(StateError('读取失败'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
