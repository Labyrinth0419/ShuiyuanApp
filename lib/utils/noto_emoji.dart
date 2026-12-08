import '../models/emoji.dart';
import 'noto_emoji_data.g.dart';
import 'url_helper.dart';

const notoEmojiFamily = 'ShuiyuanNotoEmoji';

typedef _Glyph = ({String text, String toneTemplate});

/// 映射只用于显示；发送给水源的名称、Unicode 原文和自定义图片地址不变。
abstract final class NotoEmoji {
  static final _tone = RegExp(r'^(.+):t([2-6])$');
  static final _path = RegExp(
    r'/images/emoji/(?:noto|twitter|twemoji|google|apple|facebook|emoji_one|win10)/([^/]+?)(?:/t?([2-6]))?\.png$',
  );
  static final _names = _readNames();

  static Map<String, _Glyph> _readNames() {
    final names = <String, _Glyph>{};
    for (final row in notoEmojiRows.split('\n')) {
      if (row.isEmpty || row.startsWith('@')) continue;
      final fields = row.split('|');
      final glyph = (text: fields[1], toneTemplate: fields[2]);
      names[fields[0]] = glyph;
      for (final alias in fields[3].split(' ')) {
        if (alias.isNotEmpty) names[alias] = glyph;
      }
    }
    return names;
  }

  static String? forName(String name) {
    final glyph = _names[name];
    if (glyph != null) return glyph.text;
    final tone = _tone.firstMatch(name);
    if (tone == null) return null;
    final template = _names[tone[1]]?.toneTemplate;
    if (template == null || template.isEmpty) return null;
    final modifier = String.fromCharCode(0x1f3fb + int.parse(tone[2]!) - 2);
    return template.replaceAll('~', modifier);
  }

  static String? forUrl(String url) {
    if (!url.contains('/images/emoji/')) return null;
    final uri = Uri.tryParse(url);
    if (uri == null ||
        (uri.hasAuthority && !UrlHelper.isTrustedImageHost(uri))) {
      return null;
    }
    if (!uri.path.startsWith('/images/emoji/') &&
        !uri.path.startsWith(UrlHelper.withPrefix('/images/emoji/'))) {
      return null;
    }
    final match = _path.firstMatch(uri.path);
    if (match == null) return null;
    // 站点既有 +1，也有 piñata；路径解码不能用把 + 当空格的查询串规则。
    try {
      final name = Uri.decodeComponent(match[1]!);
      return forName(match[2] == null ? name : '$name:t${match[2]}');
    } on ArgumentError {
      return null;
    }
  }

  static String sitePath(String name) =>
      '/images/emoji/noto/${name.replaceFirst(':t', '/')}.png?v=16';

  /// 标准表情的 Discourse 英文别名表（如 pig → [pig2]），供搜索离线/在线复用。
  static final Map<String, List<String>> standardAliases = _readAliases();

  static Map<String, List<String>> _readAliases() {
    final map = <String, List<String>>{};
    for (final row in notoEmojiRows.split('\n')) {
      if (row.isEmpty || row.startsWith('@')) continue;
      final fields = row.split('|');
      if (fields[3].isNotEmpty) {
        map[fields[0]] = fields[3].split(' ');
      }
    }
    return map;
  }

  /// 首次离线打开选择器时也有标准表情；站点快照优先，以保留自定义分组。
  static final Map<String, List<Emoji>> offlineGroups = _readGroups();

  static Map<String, List<Emoji>> _readGroups() {
    final groups = <String, List<Emoji>>{};
    var group = '';
    for (final row in notoEmojiRows.split('\n')) {
      if (row.isEmpty) continue;
      if (row.startsWith('@')) {
        group = row.substring(1);
        groups[group] = [];
      } else {
        final fields = row.split('|');
        final name = fields.first;
        groups[group]!.add(
          Emoji(
            name: name,
            group: group,
            url: sitePath(name),
            searchAliases: fields[3].isEmpty ? const [] : fields[3].split(' '),
          ),
        );
      }
    }
    return groups;
  }
}
