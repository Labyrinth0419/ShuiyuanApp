import 'package:flutter/material.dart';

import '../../../../plugins/local_script.dart';

/// 折叠只作用于声明了可折叠的名单，不拦截原生表情按钮的事件。
class RetortNamesPanel extends StatefulWidget {
  const RetortNamesPanel({
    super.key,
    required this.results,
    required this.pills,
    required this.openUser,
  });
  final List<List<Object>> results;
  final List<Widget> pills;
  final void Function(BuildContext anchor, String username) openUser;
  @override
  State<RetortNamesPanel> createState() => _RetortNamesPanelState();
}

class _RetortNamesPanelState extends State<RetortNamesPanel> {
  bool? overrideExpanded;
  bool? lastDefault;
  @override
  Widget build(BuildContext context) {
    final defaults = widget.results
        .expand((r) => r)
        .whereType<ScriptUserList>()
        .where((s) => s.collapsible && s.usernames.isNotEmpty)
        .firstOrNull
        ?.expanded;
    if (defaults != null && defaults != lastDefault) {
      lastDefault = defaults;
      overrideExpanded = null;
    }
    final expanded = overrideExpanded ?? defaults ?? false;
    final style = Theme.of(context).textTheme.labelSmall;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (defaults != null)
          IconButton(
            tooltip: expanded ? '收起贴表情人' : '展开贴表情人',
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            onPressed: () => setState(() => overrideExpanded = !expanded),
            icon: Icon(expanded ? Icons.expand_less : Icons.expand_more),
          ),
        for (final (i, pill) in widget.pills.indexed)
          Wrap(
            spacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              pill,
              for (final result
                  in widget.results.elementAtOrNull(i) ?? const <Object>[])
                if (result is String)
                  Text(result, style: style)
                else if (result is ScriptUserList &&
                    (result.collapsible ? expanded : result.expanded))
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      for (final (n, username) in result.usernames.indexed) ...[
                        if (n > 0) Text(result.separator, style: style),
                        Builder(
                          builder: (anchor) => Semantics(
                            link: true,
                            child: InkWell(
                              onTap: () => widget.openUser(anchor, username),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 3,
                                  horizontal: 2,
                                ),
                                child: Text(
                                  username,
                                  style: style?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
            ],
          ),
      ],
    );
  }
}
