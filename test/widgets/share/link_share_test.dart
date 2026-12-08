import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/l10n/app_localizations.dart';
import 'package:shuiyuanapp/providers/theme_provider.dart';
import 'package:shuiyuanapp/utils/share_utils.dart';

void main() {
  testWidgets(
    '点击分享不离开应用，选择复制后保留完整楼层链接',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      const url = 'https://shuiyuan.sjtu.edu.cn/t/topic/534881/8597?u=sample';
      String? copied;
      final messenger = tester.binding.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = call.arguments['text'] as String;
        }
        return null;
      });
      addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
          child: TranslationProvider(
            child: MaterialApp(
              home: Scaffold(
                body: Builder(
                  builder: (context) => TextButton(
                    onPressed: () => ShareUtils.shareLink(context, url),
                    child: const Text('测试入口'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('测试入口'));
      await tester.pumpAndSettle();
      expect(copied, isNull);
      expect(find.text('发送到其他应用'), findsOneWidget);
      await tester.tap(find.text('分享链接'));
      await tester.pumpAndSettle();
      expect(copied, url);
      expect(find.text('发送到其他应用'), findsNothing);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.windows,
      TargetPlatform.android,
    }),
  );
}
