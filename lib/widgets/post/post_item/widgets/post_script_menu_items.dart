import 'package:app_icons/app_icons.dart';
import 'package:flutter/material.dart';

import '../../../../plugins/local_script.dart';
import '../../../../plugins/plugin_manifest.dart';
import '../../../../plugins/script_labels.dart';

/// 仅在打开菜单时求值，浏览楼层不会触发脚本菜单或原文请求。
class PostScriptMenuItems extends StatelessWidget {
  const PostScriptMenuItems({
    super.key,
    required this.postId,
    required this.topicId,
    required this.postNumber,
    required this.onViewRaw,
  });

  final int postId, topicId, postNumber;
  final VoidCallback onViewRaw;

  @override
  Widget build(BuildContext context) => ScriptResults(
    hook: PluginHook.postMenuAction,
    rows: [
      {'postId': postId, 'topicId': topicId, 'postNumber': postNumber},
    ],
    builder: (results) {
      if (results.isEmpty ||
          !results.single.contains(ScriptPostMenuAction.viewRaw)) {
        return const SizedBox.shrink();
      }
      return ListTile(
        leading: Icon(
          Symbols.code_rounded,
          color: Theme.of(context).colorScheme.onSurface,
        ),
        title: const Text('查看帖子源代码'),
        onTap: onViewRaw,
      );
    },
  );
}
