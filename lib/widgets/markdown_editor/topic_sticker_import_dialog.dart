import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/s.dart';
import '../../providers/discourse_providers.dart';
import '../../services/topic_sticker_import.dart';
import '../../services/toast_service.dart';

class TopicStickerImportDialog extends ConsumerStatefulWidget {
  const TopicStickerImportDialog({super.key});

  @override
  ConsumerState<TopicStickerImportDialog> createState() =>
      _TopicStickerImportDialogState();
}

class _TopicStickerImportDialogState
    extends ConsumerState<TopicStickerImportDialog> {
  String _input = '';
  String? _error;
  bool _loading = false;

  Future<void> _submit() async {
    if (_loading) return;
    final l10n = context.l10n;
    final link = parseStickerPostLink(_input);
    if (link == null) {
      setState(() => _error = l10n.sticker_importInvalidPost);
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = ref.read(discourseServiceProvider);
      final data = await service.getStickerPackPost(
        link.topicId,
        link.postNumber!,
      );
      if (!mounted) return;
      final pack = importTopicStickerPack(
        link: link,
        raw: data.raw,
        cooked: data.cooked,
      );
      if (pack.emojis.isEmpty) {
        setState(() => _error = l10n.sticker_importEmpty);
        return;
      }
      await ref
          .read(subscribedStickerGroupsProvider.notifier)
          .saveImportedGroup(pack);
      if (!mounted) return;
      ref.invalidate(stickerGroupDetailProvider(pack.id));
      Navigator.pop(context);
      ToastService.showSuccess(l10n.common_done);
    } catch (_) {
      if (mounted) setState(() => _error = l10n.common_loadFailed);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.sticker_importFromPost),
      scrollable: true,
      content: TextField(
        autofocus: true,
        enabled: !_loading,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(
          labelText: l10n.sticker_importPostUrl,
          errorText: _error,
          errorMaxLines: 3,
        ),
        onChanged: (value) => _input = value,
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.common_cancel),
        ),
        FilledButton(
          onPressed: _loading ? null : _submit,
          child: Text(_loading ? l10n.common_loading : l10n.common_confirm),
        ),
      ],
    );
  }
}
