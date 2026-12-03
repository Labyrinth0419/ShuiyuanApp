// ignore_for_file: invalid_use_of_protected_member

part of '../post_footer_section.dart';

extension _PostFooterReactionActions on _PostFooterSectionState {
  Future<void> _pickRetort() async {
    final postId = widget.post.id;
    final emoji = await AppBottomSheet.show<String>(
      context: context,
      title: '贴表情',
      builder: (ctx) => SizedBox(
        height: MediaQuery.sizeOf(ctx).height * 0.55,
        child: EmojiPicker(
          inlineSearch: true,
          onEmojiSelected: (e) => Navigator.pop(ctx, e.name),
        ),
      ),
    );
    if (!mounted || widget.post.id != postId || emoji == null) return;
    await _changeRetort(emoji, withdraw: false);
  }

  Future<void> _changeRetort(String emoji, {required bool withdraw}) async {
    if (_isRetorting || !widget.post.canRetort) return;
    final existing = _retorts.where((r) => r.emoji == emoji).firstOrNull;
    if ((existing?.mine == true) != withdraw) return;
    final tolerance =
        PreloadedDataService().siteSettingsSync?['retort_withdraw_tolerance']
            as int?;
    if (withdraw && !existing!.canToggleAt(DateTime.now(), tolerance)) {
      setState(() {});
      ToastService.showError('已超过撤回表情的时限');
      return;
    }
    final postId = widget.post.id;
    setState(() => _isRetorting = true);
    try {
      final retorts = await _service.setPostRetort(
        postId,
        emoji,
        withdraw: withdraw,
      );
      if (!mounted || widget.post.id != postId) return;
      setState(() => _retorts = retorts);
      final params = TopicDetailNotifier.activeParamsFor(widget.topicId);
      if (params != null) {
        ref
            .read(topicDetailProvider(params).notifier)
            .updatePostRetorts(postId, retorts);
      }
    } on DioException catch (_) {
      // 网络错误已由 ErrorInterceptor 处理。
    } catch (e, s) {
      AppErrorHandler.handleUnexpected(e, s);
    } finally {
      if (mounted) setState(() => _isRetorting = false);
    }
  }

  Future<void> _toggleLike() async {
    if (_isLiking || !_like.canToggle) return;
    final postId = widget.post.id;
    HapticFeedback.lightImpact();
    setState(() => _isLiking = true);
    try {
      final summary = _like.acted
          ? await _service.unlikePost(postId)
          : await _service.likePost(postId);
      if (!mounted || widget.post.id != postId) return;
      setState(
        () => _like = widget.post.withActionsSummary(summary).nativeLike,
      );
      final params = TopicDetailNotifier.activeParamsFor(widget.topicId);
      if (params != null) {
        ref
            .read(topicDetailProvider(params).notifier)
            .updatePostActions(postId, summary);
      }
    } on DioException catch (_) {
      // 网络错误已由 ErrorInterceptor 处理。
    } catch (e, s) {
      AppErrorHandler.handleUnexpected(e, s);
    } finally {
      if (mounted) setState(() => _isLiking = false);
    }
  }
}
