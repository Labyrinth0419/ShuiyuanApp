import 'package:flutter/material.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;

import '../../../../models/topic.dart';
import '../../../../plugins/local_script.dart';
import '../../../../plugins/plugin_manifest.dart';
import '../../../../plugins/plugin_registry.dart';
import '../../../../plugins/script_labels.dart';

/// 只取顶层段落，避免把引用、代码示例或嵌入回复当成本楼公示。
List<String> noteParagraphs(String cooked) {
  final paragraphs = <String>[];
  for (final p
      in html.parseFragment(cooked).children.where((e) => e.localName == 'p')) {
    for (final node in p.querySelectorAll(
      'code,script,style,blockquote,aside',
    )) {
      node.remove();
    }
    for (final br in p.querySelectorAll('br')) {
      br.replaceWith(dom.Text('\n'));
    }
    paragraphs.add(p.text);
  }
  return paragraphs;
}

class TopicScriptNote extends StatelessWidget {
  const TopicScriptNote({super.key, required this.post, required this.topicId});
  final Post post;
  final int topicId;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: PluginRegistry.changes,
    builder: (context, _) {
      if (post.hidden ||
          post.cookedHidden ||
          post.userDeleted ||
          post.postType == 4 ||
          post.isDeleted ||
          LocalScript.active(
            PluginHook.topicPostNote,
            topicId: topicId,
          ).isEmpty) {
        return const SizedBox.shrink();
      }
      return ScriptResults(
        hook: PluginHook.topicPostNote,
        topicId: topicId,
        rows: [
          {
            'paragraphs': noteParagraphs(post.cooked),
            'createdAtMs': post.createdAt.millisecondsSinceEpoch,
          },
        ],
        builder: (results) {
          final notes = results.expand((r) => r).whereType<String>();
          if (notes.isEmpty) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              notes.join('\n'),
              style: Theme.of(context).textTheme.labelMedium,
            ),
          );
        },
      );
    },
  );
}
