import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/l10n/slang/strings.g.dart';
import 'package:shuiyuanapp/models/topic.dart';
import 'package:shuiyuanapp/utils/platform_utils.dart';
import 'package:shuiyuanapp/widgets/post/post_item/widgets/post_action_bar.dart';

void main() {
  for (final kind in [PointerDeviceKind.touch, PointerDeviceKind.mouse]) {
    testWidgets('$kind：笑脸与爱心各自响应单击，不依赖长按或悬停', (tester) async {
      PlatformUtils.debugDesktopOverride = kind == PointerDeviceKind.mouse;
      addTearDown(() => PlatformUtils.debugDesktopOverride = null);
      final repliesState = ValueNotifier(false);
      addTearDown(repliesState.dispose);
      final post = Post.fromJson({
        'id': 42,
        'actions_summary': [
          {'id': 2, 'count': 3, 'can_act': true},
        ],
      });
      var likes = 0;
      var views = 0;
      var picks = 0;
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: Scaffold(
              body: PostActionBar(
                post: post,
                isGuest: false,
                isOwnPost: false,
                isLiking: false,
                like: post.nativeLike,
                canRetort: true,
                onPickRetort: () => picks++,
                replies: const [],
                isLoadingRepliesNotifier: repliesState,
                showRepliesNotifier: repliesState,
                onToggleLike: () => likes++,
                onToggleLikeUsers: () => views++,
                onShowMoreMenu: () {},
                onToggleReplies: () {},
              ),
            ),
          ),
        ),
      );
      Future<void> click(Finder finder) async {
        final gesture = await tester.startGesture(
          tester.getCenter(finder),
          kind: kind,
        );
        await gesture.up();
        await gesture.removePointer();
        await tester.pump();
      }

      await click(find.byIcon(Icons.add_reaction_outlined));
      expect((likes, picks), (0, 1));
      await click(find.text('3'));
      expect((likes, picks, views), (0, 1, 1));
      await click(find.byIcon(Icons.favorite_border_rounded));
      expect((likes, picks, views), (1, 1, 1));
    });
  }
}
