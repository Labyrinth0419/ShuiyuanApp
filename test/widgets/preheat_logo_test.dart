import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/widgets/preheat_logo.dart';

void main() {
  testWidgets('系统要求减少动态效果时直接显示完整标志', (tester) async {
    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true),
        child: Center(child: PreheatLogo(size: 120)),
      ),
    );
    await tester.pumpAndSettle();
    final clip = tester
        .widget<ClipPath>(find.byType(ClipPath))
        .clipper!
        .getClip(const Size.square(120));
    expect(clip.contains(const Offset(58, 89)), isTrue);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('启动先显示左上水滴，再展开蓝色水源标志', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      Center(
        child: RepaintBoundary(key: key, child: const PreheatLogo(size: 120)),
      ),
    );

    Future<Uint8List> pixels() async {
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = await image.toByteData(
          format: ui.ImageByteFormat.rawStraightRgba,
        );
        image.dispose();
        return bytes!.buffer.asUint8List();
      }))!;
    }

    bool blue(Uint8List rgba, int x, int y) {
      final i = 4 * (120 * y + x);
      return rgba[i + 3] > 200 && rgba[i + 2] > rgba[i] + 45;
    }

    await tester.pump(const Duration(milliseconds: 350));
    final opening = await pixels();
    expect(blue(opening, 36, 34), isTrue, reason: '先出现标志自身的水滴');
    expect(blue(opening, 58, 89), isFalse, reason: '水面尚未展开');
    await tester.pump(const Duration(seconds: 3));
    final complete = await pixels();
    expect(blue(complete, 36, 34), isTrue);
    expect(blue(complete, 58, 89), isTrue, reason: '终态保留水源蓝色波浪');
    expect(blue(complete, 60, 3), isTrue, reason: '终态保留外圈渐变');
  });
}
