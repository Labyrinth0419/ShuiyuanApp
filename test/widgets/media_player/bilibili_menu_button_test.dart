import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:shuiyuanapp/widgets/media_player/video/bilibili_desktop_controls.dart';
import 'package:shuiyuanapp/widgets/media_player/video/bilibili_menu_button.dart';

void main() {
  for (final (label, choice) in [('1x', '1.5x'), ('480p', '360p')]) {
    testWidgets('桌面控制栏卸载 $label 后，仍能选中 $choice', (tester) async {
      final player = Player(platformPlayer: _TestPlayer());
      final controller = _TestVideoController(player);
      addTearDown(controller.notifier.dispose);
      addTearDown(player.dispose);
      final selections = <String>[];
      final settings = kDefaultMaterialDesktopVideoControlsThemeData.copyWith(
        bottomButtonBar: [
          const Spacer(),
          BilibiliMenuButton(
            tooltip: label,
            onOpen: (anchor) async {
              final result = await BilibiliMenuButton.show<String>(
                anchor,
                current: label,
                items: [
                  PopupMenuItem(value: label, child: Text(label)),
                  PopupMenuItem(value: choice, child: Text(choice)),
                ],
              );
              if (result != null) selections.add(result);
            },
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Text(label),
            ),
          ),
          const MaterialDesktopFullscreenButton(),
        ],
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(platform: TargetPlatform.windows),
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 650,
                height: 360,
                child: Video(
                  controller: controller,
                  wakelock: false,
                  controls: (state) => MaterialDesktopVideoControlsTheme(
                    normal: settings,
                    fullscreen: settings,
                    child: BilibiliDesktopControls(
                      video: state,
                      backdropColor: const Color(0x6126403C),
                      bufferingIndicatorBuilder: (_) =>
                          const CircularProgressIndicator(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: const Offset(2, 2));
      await mouse.moveTo(tester.getCenter(find.byType(Video)));
      await tester.pump(const Duration(milliseconds: 200));
      final button = tester.getCenter(find.text(label));
      await mouse.moveTo(button);
      await mouse.down(button);
      await mouse.up();
      await tester.pumpAndSettle();
      final option = tester.getCenter(find.text(choice));
      await mouse.moveTo(option);
      await tester.pump(const Duration(milliseconds: 160));
      await tester.pump(const Duration(milliseconds: 160));
      expect(find.byType(BilibiliMenuButton), findsNothing);
      await mouse.down(option);
      await mouse.up();
      await tester.pumpAndSettle();
      expect(selections, [choice]);
      await mouse.removePointer();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 4));
    });
  }

  testWidgets('桌面缓冲提示和渐变使用主题配色，控制栏隐藏时仍能提示缓冲', (tester) async {
    final platform = _TestPlayer();
    final player = Player(platformPlayer: platform);
    final controller = _TestVideoController(player);
    addTearDown(controller.notifier.dispose);
    addTearDown(player.dispose);
    final scheme = ColorScheme.fromSeed(seedColor: Colors.teal);
    final backdrop = scheme.inverseSurface.withValues(alpha: 0.38);
    const settings = kDefaultMaterialDesktopVideoControlsThemeData;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(colorScheme: scheme, platform: TargetPlatform.windows),
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 650,
              height: 360,
              child: Video(
                controller: controller,
                wakelock: false,
                controls: (state) => MaterialDesktopVideoControlsTheme(
                  normal: settings,
                  fullscreen: settings,
                  child: BilibiliDesktopControls(
                    video: state,
                    backdropColor: backdrop,
                    bufferingIndicatorBuilder: (_) =>
                        CircularProgressIndicator(color: scheme.inversePrimary),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    final scrubber = find.byType(MaterialDesktopSeekBar);
    final spinner = find.byType(CircularProgressIndicator);
    final gradientBox = find.byWidgetPredicate(
      (widget) =>
          widget is DecoratedBox &&
          widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).gradient is LinearGradient,
    );
    expect(scrubber, findsNothing);
    expect(spinner, findsNothing);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: tester.getCenter(find.byType(Video)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(scrubber, findsOneWidget);
    final gradient =
        (tester.widget<DecoratedBox>(gradientBox).decoration as BoxDecoration)
            .gradient!;
    expect(gradient.colors, [backdrop.withValues(alpha: 0), backdrop]);
    await mouse.moveTo(const Offset(2, 2));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(scrubber, findsNothing);
    platform.emitBuffering(true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      tester.widget<CircularProgressIndicator>(spinner).color,
      scheme.inversePrimary,
    );
    platform.emitBuffering(false);
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(spinner, findsNothing);
    await mouse.removePointer();
    await tester.pumpWidget(const SizedBox.shrink());
  });
}

class _TestPlayer extends PlatformPlayer {
  _TestPlayer() : super(configuration: const PlayerConfiguration());

  void emitBuffering(bool value) => bufferingController.add(value);
}

class _TestVideoController implements VideoController {
  _TestVideoController(this.player);

  @override
  final Player player;
  @override
  final notifier = ValueNotifier<PlatformVideoController?>(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
