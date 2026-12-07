import 'dart:math' as math;
import 'package:collection/collection.dart';
import 'package:flutter/widgets.dart';
import 'local_script.dart';
import 'plugin_manifest.dart';
import 'plugin_registry.dart';

/// 宿主按钮独立于标签构建，脚本失败、停用或名单更新都不改变原有操作。
class ScriptLabels extends StatelessWidget {
  const ScriptLabels({
    super.key,
    required this.hook,
    required this.rows,
    required this.builder,
  });
  final PluginHook hook;
  final List<Map<String, dynamic>> rows;
  final Widget Function(List<String> labels) builder;
  @override
  Widget build(BuildContext context) => ScriptResults(
    hook: hook,
    rows: rows,
    builder: (all) =>
        builder([for (final row in all) row.whereType<String>().join(' · ')]),
  );
}

class ScriptResults extends StatefulWidget {
  const ScriptResults({
    super.key,
    required this.hook,
    required this.rows,
    required this.builder,
    this.topicId,
  });
  final PluginHook hook;
  final int? topicId;
  final List<Map<String, dynamic>> rows;
  final Widget Function(List<List<Object>> results) builder;
  @override
  State<ScriptResults> createState() => _ScriptResultsState();
}

class _ScriptResultsState extends State<ScriptResults> {
  List<List<Object>> labels = const [];
  int revision = 0;
  @override
  void initState() {
    super.initState();
    PluginRegistry.changes.addListener(_changed);
    _refresh();
  }

  @override
  void dispose() {
    PluginRegistry.changes.removeListener(_changed);
    super.dispose();
  }

  @override
  void didUpdateWidget(ScriptResults old) {
    super.didUpdateWidget(old);
    if (old.hook != widget.hook ||
        old.topicId != widget.topicId ||
        !const DeepCollectionEquality().equals(old.rows, widget.rows)) {
      _refresh();
    }
  }

  void _changed() {
    setState(_refresh);
  }

  void _refresh() {
    labels = const [];
    final gen = ++revision;
    final rows = widget.rows;
    final active = LocalScript.active(
      widget.hook,
      topicId: widget.topicId,
    ).toList();
    if (rows.isEmpty || active.isEmpty) return;
    _render(rows, active, gen);
  }

  Future<void> _render(
    List<Map<String, dynamic>> rows,
    List<(LocalScript, ScriptFeature)> active,
    int gen,
  ) async {
    bool current() => mounted && gen == revision;
    final output = List.generate(rows.length, (_) => <Object>[]);
    for (final (p, f) in active) {
      try {
        for (int i = 0; i < rows.length; i += 64) {
          final result = await p.render(
            f,
            rows.sublist(i, math.min(i + 64, rows.length)),
            current: current,
          );
          if (!current()) return;
          for (int j = 0; j < result.length; j++) {
            if (result[j] != '') output[i + j].add(result[j]);
          }
        }
      } catch (_) {
        if (!current()) return;
        // 错误文本可能包含用户名或私信内容，不记录脚本异常正文。
      }
    }
    if (current()) setState(() => labels = output);
  }

  @override
  Widget build(BuildContext context) => widget.builder(labels);
}
