part of 'discourse_service.dart';

/// Presence 相关
mixin _PresenceMixin on _DiscourseServiceBase {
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
