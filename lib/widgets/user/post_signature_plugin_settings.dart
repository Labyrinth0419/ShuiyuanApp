import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/s.dart';
import '../../providers/discourse_providers.dart';
import '../../providers/post_signature_provider.dart';
import '../../services/toast_service.dart';
import '../markdown_editor/composer_switch_fade.dart';
import '../markdown_editor/markdown_editor.dart';
import '../markdown_editor/rich_composer/rich_composer_editor.dart';

Future<void> showPostSignaturePluginSettings(
  BuildContext context,
  WidgetRef ref,
) async {
  final userId = ref.read(currentUserProvider).value?.id;
  if (userId == null) {
    ToastService.showInfo(context.l10n.common_pleaseLogin);
    return;
  }
  final store = ref.read(postSignatureStoreProvider);
  final next = await Navigator.of(context).push<PostSignatureSettings>(
    MaterialPageRoute(
      builder: (_) => _PostSignatureEditorPage(initial: store.read(userId)),
    ),
  );
  if (next != null &&
      context.mounted &&
      ref.read(currentUserProvider).value?.id == userId) {
    await store.save(userId, next);
  }
}

class _PostSignatureEditorPage extends StatefulWidget {
  const _PostSignatureEditorPage({required this.initial});

  final PostSignatureSettings initial;

  @override
  State<_PostSignatureEditorPage> createState() =>
      _PostSignatureEditorPageState();
}

class _PostSignatureEditorPageState extends State<_PostSignatureEditorPage> {
  final _richKey = GlobalKey<RichComposerEditorState>();
  final _focus = FocusNode();
  late final _controller = TextEditingController(text: widget.initial.markdown);
  late bool _enabled = widget.initial.enabled;
  bool _sourceMode = false;

  void _switchMode(bool source) {
    _focus.unfocus();
    setState(() => _sourceMode = source);
  }

  void _save() {
    // 富文本的 Markdown 镜像存在防抖，提交前必须同步最后一次编辑。
    _richKey.currentState?.flushToController();
    final markdown = _controller.text.trim();
    if (markdown.characters.length > PostSignatureStore.maxLength) return;
    Navigator.pop(context, (enabled: _enabled, markdown: markdown));
  }

  @override
  void dispose() {
    _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final counter = ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        final length = value.text.trim().characters.length;
        final max = PostSignatureStore.maxLength;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Text(
              '$length / $max',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: length > max
                    ? Theme.of(context).colorScheme.error
                    : null,
              ),
            ),
          ),
        );
      },
    );
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(l10n.preferences_postSignature),
        actions: [TextButton(onPressed: _save, child: Text(l10n.common_save))],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: Column(
          children: [
            SwitchListTile(
              title: Text(l10n.preferences_postSignatureEnabled),
              subtitle: Text(l10n.preferences_postSignatureDesc),
              value: _enabled,
              onChanged: (value) => setState(() => _enabled = value),
            ),
            Expanded(
              child: ComposerSwitchFade(
                child: _sourceMode
                    ? MarkdownEditor(
                        controller: _controller,
                        focusNode: _focus,
                        expands: true,
                        hintText: l10n.preferences_postSignatureEditorHint,
                        metaBar: counter,
                        onSwitchToRich: () => _switchMode(false),
                      )
                    : RichComposerEditor(
                        key: _richKey,
                        controller: _controller,
                        focusNode: _focus,
                        hintText: l10n.preferences_postSignatureEditorHint,
                        metaBar: counter,
                        onFallbackToPlain: () => _switchMode(true),
                        onSwitchToSource: () => _switchMode(true),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
