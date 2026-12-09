import 'dart:async';

import 'package:app_icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/user.dart';
import '../../plugins/local_script.dart';
import '../../plugins/plugin_manifest.dart';
import '../../plugins/script_labels.dart';
import '../../providers/discourse_providers.dart';
import '../../services/received_retort_scan.dart';
import '../common/app_bottom_sheet.dart';
import '../common/emoji_text.dart';

class ReceivedRetortStatsAction extends StatelessWidget {
  const ReceivedRetortStatsAction({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) => ScriptResults(
    hook: PluginHook.profileMenuAction,
    rows: const [<String, dynamic>{}],
    builder: (rows) {
      if (!rows
          .expand((row) => row)
          .contains(ScriptProfileMenuAction.receivedRetortStats)) {
        return const SizedBox.shrink();
      }
      return IconButton(
        icon: const Icon(Symbols.bar_chart_rounded),
        tooltip: '统计被贴表情',
        onPressed: () => AppBottomSheet.show<void>(
          context: context,
          title: '被贴表情统计',
          builder: (_) => _ReceivedRetortStatsSheet(user: user),
        ),
      );
    },
  );
}

class _ReceivedRetortStatsSheet extends ConsumerStatefulWidget {
  const _ReceivedRetortStatsSheet({required this.user});

  final User user;

  @override
  ConsumerState<_ReceivedRetortStatsSheet> createState() =>
      _ReceivedRetortStatsSheetState();
}

class _ReceivedRetortStatsSheetState
    extends ConsumerState<_ReceivedRetortStatsSheet> {
  late final _scan = ReceivedRetortScan(
    userId: widget.user.id,
    username: widget.user.username,
  );
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_next());
  }

  bool _isCurrent() =>
      mounted &&
      ref.read(currentUserProvider).value?.id == widget.user.id &&
      LocalScript.active(PluginHook.profileMenuAction).isNotEmpty;

  Future<void> _next() async {
    if (_busy || !_isCurrent()) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      final service = ref.read(discourseServiceProvider);
      await _scan.scanNext(
        fetchActions: (offset) => service.getUserActions(
          widget.user.username,
          offset: offset,
          filter: '4,5',
          isSilent: true,
        ),
        fetchPost: (id) => service.getPost(id, isSilent: true),
        isCurrent: _isCurrent,
      );
    } catch (_) {
      _failed = true;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final current = ref.watch(currentUserProvider).value;
    if (current?.id != widget.user.id) return const Text('登录账号已变化，统计已停止。');
    final counts = _scan.counts;
    final total = counts.fold(0, (total, item) => total + item.value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('已统计 ${_scan.countedPosts} 条发言中的 $total 次贴表情，不含自己。'),
        if (_scan.skippedPosts > 0) Text('${_scan.skippedPosts} 条不可用，未计入。'),
        if (_busy) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(),
          const Text('正在统计本批，关闭面板会停止后续请求。'),
        ],
        if (_failed) const Text('本批未查完，已保留部分结果，可重试。'),
        if (counts.isNotEmpty)
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: counts.length,
              itemBuilder: (_, i) => ListTile(
                dense: true,
                title: EmojiText(':${counts[i].key}:'),
                trailing: Text('${counts[i].value}'),
              ),
            ),
          ),
        if (!_busy && _scan.hasMore)
          OutlinedButton(
            onPressed: _next,
            child: Text(_failed ? '继续本批' : '再查 30 条'),
          ),
      ],
    );
  }
}
