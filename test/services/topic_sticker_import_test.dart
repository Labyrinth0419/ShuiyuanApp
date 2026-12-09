import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/models/sticker.dart';
import 'package:shuiyuanapp/services/sticker_market_service.dart';
import 'package:shuiyuanapp/services/topic_sticker_import.dart';

void main() {
  const link = 'https://shuiyuan.sjtu.edu.cn/t/topic/451978/2?u=sample';
  const markdown = '![示例|120x100](upload://abc123.gif)';
  const image =
      '<img src="/secure-uploads/original/example.gif" alt="示例" data-base62-sha1="abc123" width="120" height="100">';

  test('导入仅接受水源明确楼层，不接受外站或查询字符串里的楼层', () {
    expect(parseStickerPostLink(link)?.postNumber, 2);
    expect(
      parseStickerPostLink('https://shuiyuan.sjtu.edu.cn/t/451978/2')?.topicId,
      451978,
    );
    for (final invalid in [
      'https://example.org/t/451978/2',
      'https://shuiyuan.sjtu.edu.cn/t/451978',
      'https://shuiyuan.sjtu.edu.cn/c?redirect=/t/451978/2',
    ]) {
      expect(parseStickerPostLink(invalid), isNull);
    }
  });

  test('按上传 ID 匹配一次，保留原始标记，不采用外站或没有本帖原标记的预览', () async {
    final pack = importTopicStickerPack(
      link: parseStickerPostLink(link)!,
      raw: '$markdown\n![外站](upload://foreign.png)',
      cooked:
          '$image$image<img src="https://example.org/a.png" data-base62-sha1="foreign"><img src="/uploads/b.png" data-base62-sha1="unknown">',
    );
    final sticker = pack.emojis.single;
    expect(sticker.toMarkdown(), markdown);
    expect(Uri.parse(sticker.url).host, 'shuiyuan.sjtu.edu.cn');
    expect(
      StickerGroupDetail.fromJson({
        'emojis': [sticker.toJson()],
      }).emojis.single.originalMarkdown,
      isNull,
    );

    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final client = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) => fail('本地分组不应访问市场'),
        ),
      );
    addTearDown(client.close);
    final store = StickerMarketService(prefs, dio: client);
    await store.saveImportedGroup(pack);
    await store.saveImportedGroup(pack);
    expect(store.getSubscribedGroupIds(), [pack.id]);
    expect(
      (await store.getGroupDetail(pack.id)).emojis.single.toMarkdown(),
      markdown,
    );
    await store.addRecentSticker(sticker);
    expect(store.getRecentStickers().single.toMarkdown(), markdown);
    await store.unsubscribe(pack.id);
    expect(store.getSubscribedGroupIds(), isEmpty);
    expect(store.getRecentStickers(), isEmpty);
    await expectLater(store.getGroupDetail(pack.id), throwsStateError);
  });
}
