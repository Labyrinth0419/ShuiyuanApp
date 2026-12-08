import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/models/emoji.dart';
import 'package:shuiyuanapp/utils/emoji_search.dart';
import 'package:shuiyuanapp/utils/noto_emoji.dart';

Emoji _emoji(
  String name, {
  String group = 'default',
  List<String> aliases = const [],
}) {
  return Emoji(
    name: name,
    url: '/images/emoji/custom/$name.png',
    group: group,
    searchAliases: aliases,
  );
}

void main() {
  // 模拟真实联网快照：标准表情（不含 searchAliases）+ 水源自定义表情
  late List<Emoji> catalog;
  late EmojiSearchIndex index;

  setUpAll(() {
    final standard = [
      for (final group in NotoEmoji.offlineGroups.values)
        for (final e in group) Emoji(name: e.name, url: e.url, group: e.group),
    ];
    final custom = [
      _emoji('anon_angry', group: 'default'),
      _emoji('soyo_angry', group: 'default'), // 未录入词典的新自定义表情
      _emoji('open_ai', group: '公司'),
      _emoji('seiee', group: '学校'),
      _emoji('umsjtuji', group: '学校'),
      _emoji('genshin_impact', group: '游戏'),
      _emoji('python', group: '编程语言'),
      _emoji('vacation_mode', group: 'default'),
      _emoji('mango_juice', group: 'default'),
      for (final name in ['sjtu', 'xjtu', 'sjtu_sai'])
        _emoji(name, group: '学校'),
      for (final name in ['steam', 'photoshop', 'bilibili', 'gemini'])
        _emoji(name, group: '软件服务'),
      _emoji('hatsune_miku'),
      _emoji('dota2', group: '游戏'),
      _emoji('new_custom', aliases: ['Piñata社', '甲组 Beta', '---']),
    ];
    catalog = [...standard, ...custom];
    index = EmojiSearchIndex(catalog);
  });

  group('EmojiSearchIndex', () {
    test('中文搜标准表情且精准排序：猪 → pig / pig_face', () {
      final results = index.search('猪');
      expect(results, isNotEmpty);
      expect(results.first.name, 'pig');
      expect(results.take(5).map((e) => e.name), contains('pig_face'));
    });

    test('联网快照丢失 searchAliases 时仍保留 Discourse 标准英文别名：pig2 → pig', () {
      final results = index.search('pig2');
      expect(results, isNotEmpty);
      expect(results.first.name, 'pig');
    });

    test('多词跨字段匹配且词序无关：anon 生气 / 生气 anon / anon生气', () {
      for (final q in ['anon 生气', '生气 anon', 'anon生气', '爱音 生气']) {
        final results = index.search(q);
        expect(results, isNotEmpty, reason: 'query=$q');
        expect(results.first.name, 'anon_angry', reason: 'query=$q');
      }
    });

    test('标准表情多词中英组合：cat angry / angry cat / 猫 生气 → pouting_cat', () {
      for (final q in ['cat angry', 'angry cat', '猫 生气', '生气 猫']) {
        final results = index.search(q);
        expect(results, isNotEmpty, reason: 'query=$q');
        expect(results.first.name, 'pouting_cat', reason: 'query=$q');
      }
    });

    test('社区自定义表情与概念映射：爱音 / gpt / openai / gay / 院系简称', () {
      expect(index.search('爱音').first.name, 'anon_angry');
      expect(index.search('gpt').first.name, 'open_ai');
      expect(index.search('openai').first.name, 'open_ai');
      expect(index.search('电院').first.name, 'seiee');
      expect(index.search('密院').first.name, 'umsjtuji');
      expect(index.search('原神').first.name, 'genshin_impact');

      final gayNames = index.search('gay').map((e) => e.name).toList();
      expect(gayNames, contains('kiss_man_man'));
      expect(gayNames, contains('couple_with_heart_man_man'));
    });

    test('英文短词走词边界，避免 cat→vacation / man→mango 误伤', () {
      final catNames = index.search('cat').map((e) => e.name).toSet();
      expect(catNames, contains('cat'));
      expect(catNames, contains('pouting_cat'));
      expect(catNames, isNot(contains('vacation_mode')));

      final manNames = index.search('man').map((e) => e.name).toSet();
      expect(manNames, isNot(contains('mango_juice')));
    });

    test('未入词典的新自定义表情可通过跨语言同义组命中：soyo 生气 → soyo_angry', () {
      final results = index.search('soyo 生气');
      expect(results, isNotEmpty);
      expect(results.first.name, 'soyo_angry');
    });

    test('中文分组名可检索，且 recentNames 在同档内优先', () {
      final langNames = index.search('编程语言').map((e) => e.name).toList();
      expect(langNames, contains('python'));

      final boosted = index.search('学校', recentNames: const ['umsjtuji']);
      expect(boosted.first.name, 'school');
      expect(boosted.where((e) => e.group == '学校').first.name, 'umsjtuji');
    });

    test('目录里的每个完整短码都优先返回原短码，不受词法和最近使用影响', () {
      for (final e in catalog) {
        final hits = index.search(e.name);
        expect(hits.first.name, e.name, reason: e.name);
        expect(
          hits.takeWhile((h) => h.name == e.name),
          contains(e),
          reason: e.name,
        );
      }
      for (final name in [
        'piñata',
        'åland_islands',
        'côte_d_ivoire',
        'curaçao',
        'türkiye',
        '+1',
        '-1',
      ]) {
        expect(
          index.search(':$name:', recentNames: ['new_custom']).first.name,
          name,
        );
      }
      expect(index.search('差评').first.name, '-1');
      expect(index.search('虎鲸').first.name, 'orca');
      expect(index.search('长号').first.name, 'trombone');
    });

    test('混写别名保留整体，同时允许跨字段或倒序组合查询', () {
      for (final entry in {
        'AI学院': 'sjtu_sai',
        '学院 ai': 'sjtu_sai',
        'Ｂ站': 'bilibili',
        'P图': 'photoshop',
        'G胖': 'steam',
        'V家': 'hatsune_miku',
        '刀2': 'dota2',
        'Piñata社': 'new_custom',
        'Beta 甲组': 'new_custom',
        '---': 'new_custom',
      }.entries) {
        expect(
          index.search(entry.key).first.name,
          entry.value,
          reason: entry.key,
        );
      }
    });

    test('扩展词仅匹配完整词，原输入仍可用前缀补全', () {
      for (final entry in {
        '爱音': 'lebanon',
        '猪': 'clapper_board',
        '茶': 'teacher',
        'B站': 'bus_stop',
        'P图': 'pushpin',
      }.entries) {
        expect(
          index.search(entry.key).map((e) => e.name),
          isNot(contains(entry.value)),
          reason: entry.key,
        );
      }
      expect(index.search('mang').map((e) => e.name), contains('mango_juice'));
    });

    test('同名的双子座和 Gemini 软件只继承各自来源的关键词', () {
      List<String> groups(String query) => [
        for (final e in index.search(query))
          if (e.name == 'gemini') e.group,
      ];
      expect(groups('双子座'), ['symbols']);
      expect(groups('谷歌'), ['软件服务']);
      expect(groups('大模型'), ['软件服务']);
      expect(groups('gemini'), unorderedEquals(['symbols', '软件服务']));
    });

    test('交通大学的全名和简称优先定位学校，而非院系或另一所交大', () {
      for (final q in ['上交', '上交大', '上海交大', '上海交通大学']) {
        expect(
          index.search(q, recentNames: ['xjtu', 'sjtu_sai']).first.name,
          'sjtu',
          reason: q,
        );
      }
      for (final q in ['西交', '西交大', '西安交大', '西安交通大学']) {
        expect(
          index.search(q, recentNames: ['sjtu']).first.name,
          'xjtu',
          reason: q,
        );
      }
    });

    test('空白查询返回空列表', () {
      expect(index.search(''), isEmpty);
      expect(index.search('   '), isEmpty);
    });
  });
}
