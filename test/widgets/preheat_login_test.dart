import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shuiyuanapp/l10n/app_localizations.dart';
import 'package:shuiyuanapp/services/preloaded_data_service.dart';
import 'package:shuiyuanapp/services/local_notification_service.dart';
import 'package:shuiyuanapp/widgets/common/error_view.dart';
import 'package:shuiyuanapp/widgets/preheat_gate.dart';

void main() {
  setUp(
    () => PackageInfo.setMockInitialValues(
      appName: '水源',
      packageName: 'shuiyuanapp',
      version: '1',
      buildNumber: '1',
      buildSignature: '',
    ),
  );
  Future<void> start(
    WidgetTester tester,
    Future<void> Function() preload,
  ) async {
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          navigatorKey: navigatorKey,
          home: PreheatGate(
            preload: preload,
            loginPageBuilder: (context) => Scaffold(
              body: Column(
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('测试认证成功'),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('测试取消'),
                  ),
                ],
              ),
            ),
            child: const Text('论坛主页'),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('登录取消不再自动跳转，手动登录成功后重试并进入主页', (tester) async {
    var calls = 0;
    await start(tester, () async {
      if (++calls == 1) throw const PreloadLoginRequired();
    });
    await tester.tap(find.text('测试取消'));
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(find.byType(ErrorView), findsNothing);
    expect(find.text('测试取消'), findsNothing);
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('测试认证成功'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('论坛主页'), findsOneWidget);
  });

  testWidgets('回跳后依然需要登录时不会循环弹窗', (tester) async {
    var calls = 0;
    await start(tester, () async {
      calls++;
      throw const PreloadLoginRequired();
    });
    await tester.tap(find.text('测试认证成功'));
    await tester.pumpAndSettle();
    expect(calls, 2);
    expect(find.text('测试认证成功'), findsNothing);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.text('论坛主页'), findsNothing);
  });

  testWidgets('真实解析失败保留错误提示，不引导登录', (tester) async {
    await start(tester, () async => throw const FormatException('测试格式错误'));
    expect(find.byType(ErrorView), findsOneWidget);
    expect(find.text('测试认证成功'), findsNothing);
  });
}
