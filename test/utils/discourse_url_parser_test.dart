import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/utils/discourse_url_parser.dart';
import 'package:shuiyuanapp/models/category.dart';

void main() {
  group('平行视界左栏链接解析', () {
    test('解析分类 ID', () {
      expect(DiscourseUrlParser.parseCategory('/c/develop/42')?.categoryId, 42);
      expect(DiscourseUrlParser.parseCategory('/c/42')?.categoryId, 42);
    });

    test('解析并解码标签', () {
      expect(DiscourseUrlParser.parseTag('/tag/flutter'), 'flutter');
      expect(DiscourseUrlParser.parseTag('/tag/%E4%B8%AD%E6%96%87'), '中文');
    });

    test('cooked 标签保留 data-ref，普通链接支持 canonical 和旧地址', () {
      expect(
        DiscourseUrlParser.parseTag('https://shuiyuan.sjtu.edu.cn/tag/nsfw/12'),
        'nsfw',
      );
      expect(DiscourseUrlParser.parseTag('/tags/nsfw/'), 'nsfw');
      expect(
        DiscourseUrlParser.parseTag('/tag/12-tag/12', ref: '中文::tag'),
        '中文',
      );
      expect(DiscourseUrlParser.parseTag('/tag/12-tag/12'), '12');
      for (final url in [
        '//example.org/tag/nsfw',
        '/other?next=/tag/nsfw',
        '/tag/nsfw/edit',
        '/tags/intersection/12',
        '/tag/name%2Fchild',
      ]) {
        expect(
          DiscourseUrlParser.parseTag(url, ref: 'nsfw'),
          isNull,
          reason: url,
        );
      }
    });
    test('分区 ID、分区 slug 和父子路径，不把聊天链接误当作分区', () {
      Category cat(int id, String slug, [int? parent]) => Category(
        id: id,
        slug: slug,
        name: slug,
        color: '000000',
        textColor: 'ffffff',
        parentCategoryId: parent,
      );
      final cats = {
        1: cat(1, 'parent'),
        2: cat(2, 'child', 1),
        3: cat(3, 'child', 9),
      };
      expect(
        DiscourseUrlParser.parseCategory(
          '/c/parent/child/2',
        )?.resolve(cats)?.id,
        2,
      );
      expect(
        DiscourseUrlParser.parseCategory('/c/parent/child')?.resolve(cats)?.id,
        2,
      );
      expect(
        DiscourseUrlParser.parseCategory('/c/child')?.resolve(cats),
        isNull,
      );
      expect(DiscourseUrlParser.parseCategory('/chat/c/nsfw/2'), isNull);
      expect(
        DiscourseUrlParser.parseCategory('https://example.org/c/nsfw/2'),
        isNull,
      );
    });
    test('只把真正的站点根路径识别为首页', () {
      expect(DiscourseUrlParser.isHomepage('/'), isTrue);
      expect(
        DiscourseUrlParser.isHomepage('https://shuiyuan.sjtu.edu.cn/'),
        isTrue,
      );
      expect(DiscourseUrlParser.isHomepage('/latest'), isFalse);
    });
  });
}
