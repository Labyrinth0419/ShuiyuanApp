import 'package:flutter/material.dart';
import 'package:app_icons/app_icons.dart';

import '../../../l10n/s.dart';
import 'package:m3e_ui/m3e_ui.dart';
import '../../app_logs_page.dart';

/// 调试工具卡片
///
/// 网络/CF 验证日志已合并进统一日志（JSONL），这里只提供
/// 跳转到应用日志页并预设对应类型筛选的入口。
class DebugToolsCard extends StatelessWidget {
  const DebugToolsCard({super.key});

  void _openLogs(BuildContext context, LogTypeFilter type) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AppLogsPage(initialType: type)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SegmentedCardGroup(
      children: [
        ListTile(
          leading: const Icon(Symbols.article_rounded),
          title: Text(context.l10n.appLogs_title),
          trailing: const Icon(Symbols.chevron_right_rounded, size: 20),
          onTap: () => _openLogs(context, LogTypeFilter.all),
        ),
        ListTile(
          leading: const Icon(Symbols.dns_rounded),
          title: Text(context.l10n.debugTools_networkLogs),
          subtitle: Text(context.l10n.debugTools_networkLogsDesc),
          trailing: const Icon(Symbols.chevron_right_rounded, size: 20),
          onTap: () => _openLogs(context, LogTypeFilter.network),
        ),
      ],
    );
  }
}
