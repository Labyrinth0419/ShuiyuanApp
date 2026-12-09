import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxdo_render/editor.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/l10n/app_localizations.dart';
import 'package:shuiyuanapp/models/user.dart';
import 'package:shuiyuanapp/providers/core_providers.dart';
import 'package:shuiyuanapp/providers/post_signature_provider.dart';
import 'package:shuiyuanapp/providers/theme_provider.dart';
import 'package:shuiyuanapp/services/local_notification_service.dart';
import 'package:shuiyuanapp/widgets/user/post_signature_plugin_settings.dart';

class _SignedInUser extends CurrentUserNotifier {
  @override
  Future<User?> build() async =>
      User(id: 42, username: 'sample', trustLevel: 1);
}

void main() {
  testWidgets('签名档通过富文本编辑，立即保存也不会丢掉格式', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          currentUserProvider.overrideWith(_SignedInUser.new),
        ],
        child: TranslationProvider(
          child: MaterialApp(
            navigatorKey: navigatorKey,
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) {
                  ref.watch(currentUserProvider);
                  return TextButton(
                    onPressed: () =>
                        showPostSignaturePluginSettings(context, ref),
                    child: const Text('测试入口'),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('测试入口'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final editor = tester.widget<FluxdoEditor>(find.byType(FluxdoEditor)).state;
    await tester.tap(find.byType(Switch));
    await tester.pump();
    editor.updateSelection(
      EditorSelection.collapsed(
        EditorPosition(blockId: editor.blocks.single.id, offset: 0),
      ),
    );
    editor.toggleMark(MarkKind.strong);
    editor.insertText('签名');
    await tester.pump();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    final store = PostSignatureStore(prefs);
    expect(store.read(42), (enabled: true, markdown: '**签名**'));
    expect(store.read(43).markdown, isEmpty);
  });
}
