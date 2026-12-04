import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../../utils/noto_emoji.dart';

/// 面板和正文按实际字号直接绘制，避免每个格子都分配一张图片。
class NotoEmojiGlyph extends StatelessWidget {
  const NotoEmojiGlyph(this.glyph, {super.key, this.width, this.height});
  final String glyph;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    height: height,
    child: FittedBox(
      child: Text(
        glyph,
        textScaler: TextScaler.noScaling,
        style: const TextStyle(
          inherit: false,
          fontFamily: notoEmojiFamily,
          fontSize: 32,
          color: Color(0xff000000),
        ),
      ),
    ),
  );
}

/// 已有接口需要 ImageProvider 时复用 Flutter 的图像缓存，不再下载标准表情。
class NotoEmojiImage extends ImageProvider<NotoEmojiImage> {
  const NotoEmojiImage(this.glyph, {this.scale = 1});
  final String glyph;
  final double scale;

  @override
  Future<NotoEmojiImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    NotoEmojiImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_raster());

  Future<ImageInfo> _raster() async {
    const size = 96;
    final builder =
        ui.ParagraphBuilder(
            ui.ParagraphStyle(fontFamily: notoEmojiFamily, fontSize: 72),
          )
          ..pushStyle(ui.TextStyle(color: const Color(0xff000000)))
          ..addText(glyph);
    final paragraph = builder.build()
      ..layout(const ui.ParagraphConstraints(width: 192));
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawParagraph(
      paragraph,
      Offset(
        (size - paragraph.maxIntrinsicWidth) / 2,
        (size - paragraph.height) / 2,
      ),
    );
    final picture = recorder.endRecording();
    try {
      return ImageInfo(image: await picture.toImage(size, size), scale: scale);
    } finally {
      picture.dispose();
      paragraph.dispose();
    }
  }

  @override
  bool operator ==(Object other) =>
      other is NotoEmojiImage && other.glyph == glyph && other.scale == scale;
  @override
  int get hashCode => Object.hash(glyph, scale);
}
