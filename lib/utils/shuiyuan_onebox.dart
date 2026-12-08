import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;

/// 把水源标记为 Onebox、但没有展开的独行链接转成可读卡片。只用于显示。
String repairShuiyuanOneboxes(String cooked) {
  if (!cooked.contains('onebox') ||
      (!cooked.contains('preview-error') && !_markedAnchor.hasMatch(cooked))) {
    return cooked;
  }
  final fragment = html.parseFragment(cooked);
  var changed = false;
  for (final el in fragment.querySelectorAll(
    'aside.onebox.preview-error, a.onebox',
  )) {
    if (_insideLiteralOrCard(el)) continue;
    if (el.localName == 'aside') {
      final link = el.querySelector('a[href]');
      final card = _linkCard(
        el.attributes['data-onebox-src'] ?? link?.attributes['href'],
        link?.text,
      );
      if (card != null) {
        el.replaceWith(card);
        changed = true;
      }
      continue;
    }
    final parent = el.parentNode;
    if (parent == null) continue;
    final card = _linkCard(el.attributes['href'], el.text);
    if (card == null) continue;
    if (parent is dom.DocumentFragment &&
        parent.nodes.where(_meaningful).length == 1) {
      el.replaceWith(card);
      changed = true;
      continue;
    }
    if (parent is! dom.Element || parent.localName != 'p') continue;
    // 水源会把前一行的评论和占位链接放进同一个 p，中间只有一个 br。
    final nodes = parent.nodes.toList();
    final pos = nodes.indexOf(el);
    final before = nodes.take(pos).toList();
    final after = nodes.skip(pos + 1).toList();
    while (before.isNotEmpty && !_meaningful(before.last)) {
      before.removeLast();
    }
    while (after.isNotEmpty && !_meaningful(after.first)) {
      after.removeAt(0);
    }
    bool br(dom.Node n) => n is dom.Element && n.localName == 'br';
    if ((before.isNotEmpty && !br(before.last)) ||
        (after.isNotEmpty && !br(after.first))) {
      continue;
    }
    if (before.isNotEmpty) before.removeLast();
    if (after.isNotEmpty) after.removeAt(0);
    void insertParagraph(List<dom.Node> children) {
      if (!children.any(_meaningful)) return;
      final part = parent.clone(false);
      for (final child in children) {
        part.append(child);
      }
      parent.parentNode!.insertBefore(part, parent);
    }

    insertParagraph(before);
    parent.parentNode!.insertBefore(card, parent);
    insertParagraph(after);
    parent.remove();
    changed = true;
  }
  return changed ? fragment.outerHtml : cooked;
}

final _markedAnchor = RegExp(
  r'''<a\s[^>]*\bclass\s*=\s*["'][^"']*\bonebox\b''',
  caseSensitive: false,
);

bool _meaningful(dom.Node n) => n is! dom.Text || n.data.trim().isNotEmpty;

bool _insideLiteralOrCard(dom.Element node) {
  for (var p = node.parent; p != null; p = p.parent) {
    if (const {
      'pre',
      'code',
      'aside',
      'blockquote',
      'a',
      'template',
    }.contains(p.localName)) {
      return true;
    }
  }
  return false;
}

dom.Element? _linkCard(String? href, String? text) {
  final uri = Uri.tryParse(href ?? '');
  if (uri == null ||
      !{'https', 'http'}.contains(uri.scheme) ||
      uri.host.isEmpty ||
      uri.userInfo.isNotEmpty) {
    return null;
  }
  final label = text?.trim() ?? '';
  final hasLabel =
      label.isNotEmpty &&
      label != href &&
      !label.startsWith('https://') &&
      !label.startsWith('http://');
  final title = hasLabel
      ? label
      : uri.path.split('/').where((p) => p.isNotEmpty).join(' / ');
  final card = dom.Element.tag('aside')
    ..classes.addAll(['onebox', 'shuiyuan-link-card'])
    ..attributes['data-onebox-src'] = href!;
  if (hasLabel) card.attributes['data-link-label'] = 'true';
  final link = dom.Element.tag('a')..attributes['href'] = href;
  card.append(
    dom.Element.tag('header')
      ..classes.add('source')
      ..append(link.clone(false)..text = uri.host),
  );
  card.append(
    dom.Element.tag('h3')
      ..append(link..text = title.isEmpty ? uri.host : title),
  );
  return card;
}

/// 仅从已知视频页提取公开标识，播放器地址始终由固定平台域名构造。
typedef OneboxVideo = ({String provider, String id, Uri page, Uri player});

OneboxVideo? oneboxVideoFor(String url) {
  final u = Uri.tryParse(url);
  if (u == null ||
      !{'https', 'http'}.contains(u.scheme) ||
      u.userInfo.isNotEmpty ||
      u.hasPort) {
    return null;
  }
  final parts = u.path.split('/').where((s) => s.isNotEmpty).toList();
  if (const {
    'youtube.com',
    'www.youtube.com',
    'm.youtube.com',
    'youtu.be',
  }.contains(u.host)) {
    final q = _videoParams(u);
    String? id;
    if (u.host == 'youtu.be') {
      if (parts.length == 1) id = parts.first;
    } else if (u.path == '/watch') {
      id = q['v'];
    } else if (parts.length == 2 &&
        const {'shorts', 'embed', 'live'}.contains(parts.first)) {
      id = parts.last;
    }
    if (id == null || !_youtubeId.hasMatch(id)) return null;
    final t = q['t'] ?? q['start'] ?? '';
    final match = _timestamp.firstMatch(t);
    final start =
        int.tryParse(t) ??
        (match == null
            ? 0
            : (int.tryParse(match[1] ?? '') ?? 0) * 3600 +
                  (int.tryParse(match[2] ?? '') ?? 0) * 60 +
                  (int.tryParse(match[3] ?? '') ?? 0));
    return (
      provider: 'youtube',
      id: id,
      page: Uri.https('www.youtube.com', '/watch', {
        'v': id,
        if (start > 0) 't': '$start',
      }),
      player: Uri.https('www.youtube.com', '/embed/$id', {
        'autoplay': '1',
        'rel': '0',
        if (start > 0) 'start': '$start',
      }),
    );
  }
  if (!const {
        'www.bilibili.com',
        'bilibili.com',
        'm.bilibili.com',
      }.contains(u.host) ||
      parts.length != 2 ||
      parts.first != 'video') {
    return null;
  }
  final id = parts.last;
  if (!_biliId.hasMatch(id)) return null;
  final p = int.tryParse(_videoParams(u)['p'] ?? '') ?? 1;
  return (
    provider: 'bilibili',
    id: id,
    page: Uri.https(
      'www.bilibili.com',
      '/video/$id',
      p > 1 ? {'p': '$p'} : null,
    ),
    player: Uri.https('player.bilibili.com', '/player.html', {
      if (id.startsWith('BV')) 'bvid': id else 'aid': id.substring(2),
      if (p > 1) 'p': '$p',
      'autoplay': '1',
    }),
  );
}

Map<String, String> _videoParams(Uri uri) {
  try {
    return uri.queryParameters;
  } on FormatException {
    // 带有无效 UTF-8 的旧链接仍可作为普通链接打开。
    return const {};
  }
}

final _youtubeId = RegExp(r'^[A-Za-z0-9_-]{11}$');
final _biliId = RegExp(r'^(BV[A-Za-z0-9]{10}|av[1-9][0-9]*)$');
final _timestamp = RegExp(r'^(?:(\d{1,5})h)?(?:(\d{1,3})m)?(?:(\d{1,6})s)?$');
