import 'dart:math' as math;

import '../models/emoji.dart';
import 'emoji_search_dict.dart';
import 'noto_emoji.dart';
import 'noto_emoji_keywords.g.dart';

typedef _NotoKw = ({String zhCore, List<String> zhExtra, List<String> enExtra});

/// 表情面板的离线多词搜索索引，结果始终保留站点原始表情。
class EmojiSearchIndex {
  EmojiSearchIndex(List<Emoji> emojis)
    : _docs = [for (final e in emojis) _index(e)] {
    for (final doc in _docs) {
      for (final term in doc.words.keys) {
        _df.update(term, (n) => n + 1, ifAbsent: () => 1);
      }
    }
  }

  final List<_IndexedEmoji> _docs;
  final _df = <String, int>{};
  static List<Emoji>? _cachedSource;
  static EmojiSearchIndex? _cachedIndex;

  static List<Emoji> searchAll(
    List<Emoji> allEmojis,
    String query, {
    List<String> recentNames = const [],
  }) {
    if (query.trim().isEmpty || allEmojis.isEmpty) return const [];
    if (!identical(_cachedSource, allEmojis)) {
      _cachedIndex = EmojiSearchIndex(allEmojis);
      _cachedSource = allEmojis;
    }
    return _cachedIndex!.search(query, recentNames: recentNames);
  }

  List<Emoji> search(String query, {List<String> recentNames = const []}) {
    var whole = _normalize(query);
    if (whole.length > 2 && whole.startsWith(':') && whole.endsWith(':')) {
      whole = whole.substring(1, whole.length - 1).trim();
    }
    if (whole.isEmpty) return const [];
    final compact = whole.replaceAll(_compactStrip, '');
    final parts = _tokens(whole);
    final tokens = parts.map((token) {
      final synonyms = _synonyms[token] ?? const <String>{};
      final han = _han.hasMatch(token);
      return (
        term: token,
        weight: _idf(token),
        han: han,
        // B站、P图等多词查询中的单字母不是所有 B/P 开头英文词的前缀。
        wholeWordOnly:
            !han &&
            (synonyms.isNotEmpty || (parts.length > 1 && token.length == 1)),
        alternatives: [
          for (final alt in synonyms)
            if (alt != token) (term: alt, weight: 0.88 * _idf(alt)),
        ],
      );
    }).toList();
    final recent = {
      for (var i = 0; i < recentNames.length; i++)
        _normalize(recentNames[i]): recentNames.length - i,
    };
    final hits = <({int tier, double score, int recent, _IndexedEmoji doc})>[];
    for (final doc in _docs) {
      // 先认完整名字和别名。它们不必能拆成可检索的词（例如 piñata、-1）。
      final tier = doc.exactTier(whole, compact);
      var score = 0.0;
      if (tier == 0) {
        if (tokens.isEmpty) continue;
        for (final q in tokens) {
          var best =
              doc.matchInput(
                q.term,
                han: q.han,
                wholeWordOnly: q.wholeWordOnly,
              ) *
              q.weight;
          for (final alt in q.alternatives) {
            // 扩展出来的词只认完整词元，不能让 boar 命中 board、anon 命中 Lebanon。
            final weight = doc.words[alt.term];
            if (weight != null) best = math.max(best, weight * alt.weight);
          }
          if (best == 0) {
            score = 0;
            break;
          }
          score += best;
        }
        if (score == 0) continue;
      }
      hits.add((
        tier: tier,
        score: score,
        recent: recent[doc.name] ?? 0,
        doc: doc,
      ));
    }
    hits.sort((a, b) {
      var cmp = b.tier.compareTo(a.tier);
      if (cmp != 0) return cmp;
      cmp = b.score.compareTo(a.score);
      if (cmp != 0) return cmp;
      cmp = b.recent.compareTo(a.recent);
      if (cmp != 0) return cmp;
      cmp = a.doc.name.length.compareTo(b.doc.name.length);
      if (cmp != 0) return cmp;
      return a.doc.name.compareTo(b.doc.name);
    });
    return [for (final hit in hits) hit.doc.emoji];
  }

  double _idf(String term) => 0.55 + 0.45 / math.log(2 + (_df[term] ?? 1));

  static final _separators = RegExp(r'[\s_\-:/：]+');
  static final _compactStrip = RegExp(r'[\s_\-]+');
  static final _han = RegExp(r'[\u3400-\u9fff]');
  static final _boundary = RegExp(
    r'(?<=[\u3400-\u9fff])(?=[a-z0-9+])|(?<=[a-z0-9+])(?=[\u3400-\u9fff])',
  );

  static String _normalize(String s) {
    final buf = StringBuffer();
    for (final c in s.codeUnits) {
      if (c == 0x3000) {
        buf.writeCharCode(0x20);
      } else if (c >= 0xff01 && c <= 0xff5e) {
        buf.writeCharCode(c - 0xfee0);
      } else {
        buf.writeCharCode(c);
      }
    }
    return buf.toString().trim().toLowerCase();
  }

  static List<String> tokenizeQuery(String raw) => _tokens(_normalize(raw));

  static List<String> _tokens(String normalized) {
    if (normalized == '-1' || normalized == '+1') return [normalized];
    return {
      for (final part in normalized.split(_separators))
        for (final token in part.split(_boundary))
          if (token.isNotEmpty) token,
    }.toList();
  }

  static final _synonyms = _buildSynonyms();
  static Map<String, Set<String>> _buildSynonyms() {
    final result = <String, Set<String>>{};
    for (final group in emojiSynonymGroups) {
      final normalized = group.map(_normalize).toSet();
      for (final term in normalized) {
        (result[term] ??= {}).addAll(normalized);
      }
    }
    return result;
  }

  static final _keywords = <String, _NotoKw>{
    for (final line in notoEmojiKeywordRows.trim().split('\n'))
      if (line.split('|') case [final name, final zhCore, final zh, final en])
        name: (
          zhCore: zhCore,
          zhExtra: zh.isEmpty ? const [] : zh.split(','),
          enExtra: en.isEmpty ? const [] : en.split(' '),
        ),
  };

  static _IndexedEmoji _index(Emoji emoji) {
    final name = _normalize(emoji.name);
    // 站点上传的 Gemini 图标与标准双子座短码相同，不能仅按名字合并词库。
    final standard = NotoEmoji.forUrl(emoji.url) != null;
    final kw = standard ? _keywords[name] : null;
    final manual = standard ? standardEmojiKeywords : customEmojiKeywords;
    final aliases = {
      ...emoji.searchAliases.map(_normalize),
      if (standard) ...?NotoEmoji.standardAliases[emoji.name]?.map(_normalize),
      ...?manual[name]?.map(_normalize),
    }..remove('');
    final nameTokens = _tokens(name);
    final compact =
        nameTokens.length > 1 && (name.contains('_') || name.contains('-'))
        ? name.replaceAll(_compactStrip, '')
        : null;
    final zhCore = _normalize(kw?.zhCore ?? '');
    final words = <String, int>{};
    void add(String word, int weight) {
      if (word.isNotEmpty && weight > (words[word] ?? 0)) words[word] = weight;
    }

    void addField(String field, int weight) {
      add(field, weight);
      for (final token in _tokens(field)) {
        add(token, weight);
      }
    }

    add(name, 120);
    if (compact != null) add(compact, 118);
    for (final token in nameTokens) {
      add(token, 90);
    }
    addField(zhCore, 115);
    for (final alias in aliases) {
      addField(alias, _han.hasMatch(alias) ? 110 : 88);
    }
    for (final extra in [...?kw?.zhExtra, ...?kw?.enExtra]) {
      final term = _normalize(extra);
      addField(term, _han.hasMatch(term) ? 68 : 62);
    }
    if (_han.hasMatch(emoji.group)) addField(_normalize(emoji.group), 48);
    return _IndexedEmoji(emoji, name, compact, aliases, zhCore, words);
  }
}

class _IndexedEmoji {
  const _IndexedEmoji(
    this.emoji,
    this.name,
    this.compactName,
    this.aliases,
    this.zhCore,
    this.words,
  );
  final Emoji emoji;
  final String name;
  final String? compactName;
  final Set<String> aliases;
  final String zhCore;
  final Map<String, int> words;

  int exactTier(String query, String compactQuery) {
    if (name == query) return 3;
    if (aliases.contains(query) || zhCore == query) return 2;
    if (compactName == compactQuery) return 1;
    return 0;
  }

  int matchInput(
    String term, {
    required bool han,
    required bool wholeWordOnly,
  }) {
    final exact = words[term];
    if (exact != null) return exact;
    // man、tea 等完整英文概念已能按词匹配；不再把 mango、teacher 当成补全。
    if (wholeWordOnly) return 0;
    var best = 0;
    for (final entry in words.entries) {
      if (entry.key.startsWith(term)) {
        best = math.max(best, entry.value * 3 ~/ 4);
      } else if (han && entry.key.contains(term)) {
        best = math.max(best, entry.value * 2 ~/ 3);
      } else if (!han &&
          term.length >= 4 &&
          entry.value >= 88 &&
          entry.key.contains(term)) {
        best = math.max(best, 22);
      }
    }
    return best;
  }
}
