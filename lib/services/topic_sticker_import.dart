import 'package:html/parser.dart' as html;

import '../config/site_config.dart';
import '../models/sticker.dart';
import '../utils/discourse_url_parser.dart';
import '../utils/url_helper.dart';

const importedStickerPrefix = 'sy-post-';

TopicLinkInfo? parseStickerPostLink(String input) {
  final uri = Uri.tryParse(input.trim());
  if (uri == null ||
      !SiteConfig.isLoginReturnUri(uri) ||
      !uri.path.startsWith('/t/')) {
    return null;
  }
  final link = DiscourseUrlParser.parseTopic(uri.path);
  return link != null && link.topicId > 0 && (link.postNumber ?? 0) > 0
      ? link
      : null;
}

final _uploadedImage = RegExp(
  r'!\[[^\]\r\n]*\]\(upload://([A-Za-z0-9]+)\.[A-Za-z0-9]+\)',
);

/// 只用 cooked 里的同站图片作为预览，发送时保留同一个上传 ID 的原始 Markdown。
StickerGroupDetail importTopicStickerPack({
  required TopicLinkInfo link,
  required String raw,
  required String cooked,
}) {
  final id = '$importedStickerPrefix${link.topicId}-${link.postNumber}';
  final source = <String, String>{};
  for (final m in _uploadedImage.allMatches(raw)) {
    source.putIfAbsent(m.group(1)!, () => m.group(0)!);
  }
  final result = <StickerItem>[];
  final matched = <String>{};
  for (final image
      in html.parseFragment(cooked).querySelectorAll('img[data-base62-sha1]')) {
    final code = image.attributes['data-base62-sha1']!;
    final markdown = source[code];
    if (markdown == null || matched.contains(code)) continue;
    final url = UrlHelper.resolveUrl(image.attributes['src'] ?? '');
    final uri = Uri.tryParse(url);
    if (uri == null ||
        !SiteConfig.isLoginReturnUri(uri) ||
        !(uri.path.startsWith('/secure-uploads/') ||
            uri.path.startsWith('/uploads/'))) {
      continue;
    }
    matched.add(code);
    final name = image.attributes['alt']?.trim() ?? '';
    result.add(
      StickerItem(
        id: '$id-$code',
        name: name.isEmpty ? code : name,
        url: uri.removeFragment().replace(query: '').toString(),
        width: int.tryParse(image.attributes['width'] ?? '') ?? 0,
        height: int.tryParse(image.attributes['height'] ?? '') ?? 0,
        groupId: id,
        originalMarkdown: markdown,
      ),
    );
    if (result.length == 150) break;
  }
  return StickerGroupDetail(
    id: id,
    name: '${link.topicId}/${link.postNumber}',
    icon: result.firstOrNull?.url ?? '',
    emojis: result,
  );
}
