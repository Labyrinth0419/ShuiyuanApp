import 'package:flutter/material.dart';

/// 菜单弹出后，桌面控制栏可能卸载按钮；结果由播放器而不是按钮接收。
class BilibiliMenuButton extends StatelessWidget {
  const BilibiliMenuButton({
    super.key,
    required this.tooltip,
    required this.child,
    required this.onOpen,
  });

  final String tooltip;
  final Widget child;
  final ValueChanged<BuildContext> onOpen;

  static Future<T?> show<T>(
    BuildContext anchor, {
    required List<PopupMenuEntry<T>> items,
    T? current,
  }) {
    final box = anchor.findRenderObject()! as RenderBox;
    final overlay =
        Navigator.of(anchor).overlay!.context.findRenderObject()! as RenderBox;
    return showMenu<T>(
      context: anchor,
      position: RelativeRect.fromRect(
        box.localToGlobal(Offset.zero, ancestor: overlay) & box.size,
        Offset.zero & overlay.size,
      ),
      initialValue: current,
      items: items,
    );
  }

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(onTap: () => onOpen(context), child: child),
  );
}
