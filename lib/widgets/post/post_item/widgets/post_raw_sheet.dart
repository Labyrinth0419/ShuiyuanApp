import 'package:app_icons/app_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../l10n/s.dart';
import '../../../../services/toast_service.dart';
import '../../../../utils/dialog_utils.dart';
import '../../../common/app_bottom_sheet.dart';

void showPostRawSheet(
  BuildContext context, {
  required int postNumber,
  required Future<String?> Function() loadRaw,
}) {
  showAppBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => PostRawSheet(postNumber: postNumber, loadRaw: loadRaw),
  );
}

/// 原文只留在当前面板内，不传给脚本，也不改变正文渲染和阅读位置。
class PostRawSheet extends StatefulWidget {
  const PostRawSheet({
    super.key,
    required this.postNumber,
    required this.loadRaw,
  });

  final int postNumber;
  final Future<String?> Function() loadRaw;

  @override
  State<PostRawSheet> createState() => _PostRawSheetState();
}

class _PostRawSheetState extends State<PostRawSheet> {
  Future<String?>? _raw;

  Future<void> _copy(String raw) async {
    await Clipboard.setData(ClipboardData(text: raw));
    if (mounted) {
      ToastService.showSuccess(context.l10n.common_copiedToClipboard);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<String?>(
    // 让 FutureBuilder 在发起请求的同一帧订阅，避免重试立即失败时异常无人接收。
    future: _raw ??= widget.loadRaw(),
    builder: (context, snapshot) {
      final loading = snapshot.connectionState != ConnectionState.done;
      final raw = loading || snapshot.hasError ? null : snapshot.data;
      return AppSheetScaffold(
        title: '帖子源代码 · #${widget.postNumber}',
        maxHeightFactor: 0.85,
        actions: [
          IconButton(
            tooltip: '复制全部',
            onPressed: raw == null ? null : () => _copy(raw),
            icon: const Icon(Symbols.content_copy_rounded),
          ),
        ],
        child: SingleChildScrollView(
          child: loading
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              : raw == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('无法获取原文，可能没有访问权限或请求失败。'),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => setState(() => _raw = null),
                      child: const Text('重试'),
                    ),
                  ],
                )
              : raw.isEmpty
              ? const Text('原文为空。')
              : SelectableText(
                  raw,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontFamily: 'monospace',
                    height: 1.5,
                  ),
                ),
        ),
      );
    },
  );
}
