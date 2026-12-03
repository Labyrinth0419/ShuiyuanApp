import 'package:flutter/material.dart';
import 'package:app_icons/app_icons.dart';

import '../../l10n/s.dart';
import '../../pages/network_settings_page/widgets/debug_tools_card.dart';
import '../../pages/network_settings_page/widgets/eruda_card.dart';
import '../../pages/network_settings_page/widgets/rate_limit_card.dart';
import '../settings_model.dart';

/// 网络设置数据声明
List<SettingsGroup> buildNetworkGroups(BuildContext context) {
  final l10n = context.l10n;
  return [
    // 高级
    SettingsGroup(
      title: l10n.networkSettings_advanced,
      icon: Symbols.settings_rounded,
      wrapInCard: false,
      items: [
        CustomModel(
          id: 'rateLimit',
          title: l10n.networkSettings_rateLimitTitle,
          subtitle: l10n.networkSettings_advanced,
          builder: (context, ref) => const RateLimitCard(),
        ),
      ],
    ),

    // 调试
    SettingsGroup(
      title: l10n.networkSettings_debug,
      icon: Symbols.bug_report_rounded,
      wrapInCard: false,
      items: [
        CustomModel(
          id: 'debugTools',
          title: l10n.appLogs_title,
          subtitle: l10n.networkSettings_debug,
          builder: (context, ref) => const DebugToolsCard(),
        ),
        CustomModel(
          id: 'erudaConsole',
          title: 'Eruda 调试控制台',
          subtitle: l10n.networkSettings_debug,
          builder: (context, ref) => const ErudaCard(),
        ),
      ],
    ),
  ];
}
