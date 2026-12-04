part of 'discourse_service.dart';

/// Presence 相关
mixin _PresenceMixin on _DiscourseServiceBase {
  bool get allowsPresence => currentUserNotifier.value?.hidePresence == false &&
      PreloadedDataService().currentUserSync?['user_option']?['hide_presence'] != true;

  /// 上报帖子阅读时间
  Future<int?> topicsTimings({
    required int topicId,
    required int topicTime,
    required Map<int, int> timings,
  }) async {
    try {
      if (!isAuthenticated) return null;
      final data = <String, dynamic>{
        'topic_id': topicId,
        'topic_time': topicTime,
      };
      timings.forEach((k, v) => data['timings[$k]'] = v);

      final response = await _dio.post(
        '/topics/timings',
        data: data,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {
            'X-SILENCE-LOGGER': 'true',
            'Discourse-Background': 'true',
          },
          extra: {FluxRequestKeys.isSilent: true, FluxRequestKeys.skipRedirect: true},
        ),
      );
      return response.statusCode;
    } on DioException catch (e) {
      debugPrint('[DiscourseService] topicsTimings failed: ${e.response?.statusCode}');
      return e.response?.statusCode;
    }
  }

  TypingReporter typingReporter(String channel, {bool topicReply = false}) => TypingReporter(
    (present) => unawaited(updatePresence(
      presentChannels: present ? [channel] : null,
      leaveChannels: present ? null : [channel],
    )),
    enabled: () => ForumPresence.foreground && ForumActivity.typing.enabled &&
        isAuthenticated && allowsPresence && (!topicReply ||
            PreloadedDataService().siteSettingsSync?['presence_enabled'] == true),
  );

  /// 更新 Presence 状态
  Future<void> updatePresence({
    List<String>? presentChannels,
    List<String>? leaveChannels,
  }) async {
    if (!isAuthenticated || !ForumActivity.typing.enabled || !allowsPresence) return;

    final clientId = MessageBusService().clientId;
    final data = <String, dynamic>{
      'client_id': clientId,
    };

    if (presentChannels != null && presentChannels.isNotEmpty) {
      data['present_channels[]'] = presentChannels;
    }
    if (leaveChannels != null && leaveChannels.isNotEmpty) {
      data['leave_channels[]'] = leaveChannels;
    }

    try {
      await _dio.post(
        '/presence/update',
        data: data,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {
            'X-SILENCE-LOGGER': 'true',
            'Discourse-Background': 'true',
          },
          extra: ForumActivity.typing.requestOptions,
        ),
      );
    } on DioException catch (e) {
      debugPrint('[DiscourseService] updatePresence failed: ${e.response?.statusCode}');
    }
  }

  /// 获取话题回复 presence 状态
  Future<PresenceResponse> getPresence(int topicId) async {
    final response = await _dio.get(
      '/presence/get',
      queryParameters: {
        'channels[]': '/discourse-presence/reply/$topicId',
      },
    );
    return PresenceResponse.fromJson(response.data, topicId);
  }

  /// 获取预加载的话题追踪频道元数据
  Future<Map<String, dynamic>?> getPreloadedTopicTrackingMeta() async {
    final preloaded = PreloadedDataService();
    return preloaded.getTopicTrackingStateMeta();
  }
}
