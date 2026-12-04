import 'package:flutter/widgets.dart';

import '../../../services/topic_reading_session.dart';

/// 保活面板、弹层下面的路由和后台窗口都有布局，但不算正在阅读。
class ReadingViewport extends StatefulWidget {
  const ReadingViewport({
    super.key,
    required this.session,
    required this.active,
    required this.onActive,
    required this.child,
  });
  final TopicReadingSession session;
  final bool active;
  final VoidCallback onActive;
  final Widget child;

  @override
  State<ReadingViewport> createState() => _ReadingViewportState();
}

class _ReadingViewportState extends State<ReadingViewport>
    with WidgetsBindingObserver {
  bool _current = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _current = ModalRoute.isCurrentOf(context) == true;
    _sync();
  }

  @override
  void didUpdateWidget(ReadingViewport oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) => _sync();

  void _sync() {
    if (widget.active &&
        _current &&
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      widget.session.start();
      widget.onActive();
    } else {
      widget.session.pause();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.session.pause();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
