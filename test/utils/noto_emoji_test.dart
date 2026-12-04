import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxdo_render/fluxdo_render.dart' show EmojiTypography;
import 'package:shuiyuanapp/services/discourse_cache_manager.dart';
import 'package:shuiyuanapp/services/emoji_handler.dart';
import 'package:shuiyuanapp/utils/noto_emoji.dart';
import 'package:shuiyuanapp/widgets/common/emoji_text.dart';
import 'package:shuiyuanapp/widgets/common/noto_emoji_glyph.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const example =
      'https://shuiyuan.sjtu.edu.cn/images/emoji/noto/smiling_face_with_three_hearts.png?v=16';

  test('水源地址、旧缓存、别名和肤色映射到本地同一个字形', () {
    expect(
      EmojiHandler().getEmojiUrl(':smiling_face_with_three_hearts:'),
      example,
    );
    expect(emojiImageProvider(example), const NotoEmojiImage('🥰'));
    expect(discourseImageProvider(example), const NotoEmojiImage('🥰'));
    expect(NotoEmoji.forName('smiling_face_with_hearts'), '🥰');
    expect(NotoEmoji.forName('woman_technologist:t4'), '👩🏽‍💻');
    expect(NotoEmoji.forName('flag_cn'), '🇨🇳');
    expect(NotoEmoji.forName('one'), '1️⃣');
    expect(NotoEmoji.forUrl('/images/emoji/twitter/wave/t3.png?v=12'), '👋🏼');
    expect(NotoEmoji.forUrl('/images/emoji/noto/wave/3.png?v=16'), '👋🏼');
    expect(NotoEmoji.forUrl('/images/emoji/noto/%2B1/6.png?v=16'), '👍🏿');
  });

  test('自定义、未知和外部同名图片不误替换', () {
    for (final url in [
      '/uploads/default/original/1X/heart.png',
      '/uploads/images/emoji/noto/heart.png',
      '/images/emoji/custom/heart.png',
      '/images/emoji/noto/unknown_custom_42.png',
      'https://other.invalid/images/emoji/noto/heart.png',
    ]) {
      expect(
        emojiImageProvider(url),
        isNot(isA<NotoEmojiImage>()),
        reason: url,
      );
    }
  });

  test('离线目录中每项可在本地显示，仍使用站点短代码发送', () {
    final entries = NotoEmoji.offlineGroups.values.expand((e) => e);
    expect(entries.length, greaterThan(1800));
    for (final e in entries) {
      expect(NotoEmoji.forUrl(e.url), isNotNull, reason: e.name);
    }
    final love = entries.singleWhere(
      (e) => e.name == 'smiling_face_with_three_hearts',
    );
    expect(love.searchAliases, contains('smiling_face_with_hearts'));
  });

  test('只切换 Emoji 字素，数字、文本变体、复制内容和 UTF-16 偏移不变', () {
    const source = '123 © ❤︎ 🥰👩🏽‍💻🇨🇳1️⃣ 结束';
    final runs = EmojiTypography.textRuns(source).toList();
    expect(runs.map((r) => r.$1).join(), source);
    expect(runs.where((r) => r.$2).map((r) => r.$1), [
      '🥰',
      '👩🏽‍💻',
      '🇨🇳',
      '1️⃣',
    ]);
    expect(EmojiText.unicodeSpans(source).single.toPlainText(), source);
  });

  testWidgets('标准短代码直接绘制字形，无需图片下载', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: EmojiText(':smiling_face_with_three_hearts:')),
    );
    expect(
      tester.widget<NotoEmojiGlyph>(find.byType(NotoEmojiGlyph)).glyph,
      '🥰',
    );
    expect(find.byType(Image), findsNothing);
  });
}
