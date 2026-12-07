import 'package:dio/dio.dart';
import '../models/forum_preferences.dart';
import '../models/user.dart';
import 'auth_session.dart';
import 'discourse/discourse_service.dart';
import 'network/flux_request_spec.dart';
import 'preloaded_data_service.dart';

/// 限定为打开页面时的本人会话，防止切换账号后用旧表单写回。
class ForumPreferencesApi {
  ForumPreferencesApi(this.userId, this.username, this.service)
    : _generation = AuthSession().generation;
  final int userId, _generation;
  String username;
  final DiscourseService service;
  String get _path => '/u/${Uri.encodeComponent(username)}';
  void checkSession() {
    if (!AuthSession().isValid(_generation) ||
        !service.isAuthenticated ||
        service.currentUserNotifier.value?.id != userId) {
      throw const FormatException('当前登录账号已改变，请重新打开设置。');
    }
  }

  Future<Map<String, dynamic>> _request(
    String path, {
    String method = 'GET',
    Object? data,
  }) async {
    checkSession();
    final r = await service.dio.request(
      path,
      cancelToken: AuthSession().cancelToken,
      data: data,
      options: Options(
        method: method,
        contentType: data is FormData ? null : Headers.jsonContentType,
        validateStatus: (s) => s != null && s >= 200 && s < 300,
        extra: {
          FluxRequestKeys.skipRedirect: true,
          FluxRequestKeys.skipNetworkLog: true,
          FluxRequestKeys.noRecovery: true,
          FluxRequestKeys.showErrorToast: false,
        },
      ),
    );
    checkSession();
    if (r.statusCode == 204) return {};
    final result = r.data;
    if (result is! Map<String, dynamic> ||
        result['success'] == false ||
        result.containsKey('errors')) {
      throw const FormatException('水源未确认这次操作，请刷新后重试。');
    }
    return result;
  }

  Future<ForumPreferences> load() async {
    final response = await _request('$_path.json');
    final user = response['user'];
    if (user is! Map<String, dynamic> ||
        user['id'] != userId ||
        user['can_edit'] != true ||
        user['user_option'] is! Map<String, dynamic>) {
      throw const FormatException('无法读取此账号的私有偏好。');
    }
    final preloaded = PreloadedDataService();
    return ForumPreferences(
      user,
      await preloaded.getSiteSettings() ?? {},
      await preloaded.getSite() ?? {},
    );
  }

  Future<void> save(
    ForumPreferences prefs,
    ForumPrefSection section,
    Map<String, dynamic> edits, {
    Map<String, dynamic>? schedule,
  }) async {
    final data = prefs.changes(section, edits);
    if (schedule != null &&
        section == ForumPrefSection.notifications &&
        prefs.user['user_notification_schedule'] is Map) {
      data['user_notification_schedule'] = schedule;
    }
    if (data.isEmpty) return;
    final result = await _request('$_path.json', method: 'PUT', data: data);
    final user = result['user'];
    if (user is! Map<String, dynamic> || user['id'] != userId) {
      throw const FormatException('水源没有返回本人资料，请刷新核对。');
    }
    if (data.containsKey('hide_presence')) {
      final hidden = user['user_option']?['hide_presence'];
      final cached = PreloadedDataService().currentUserSync;
      if (hidden is bool && cached?['id'] == userId) {
        (cached!.putIfAbsent('user_option', () => <String, dynamic>{})
                as Map)['hide_presence'] =
            hidden;
      }
      service.currentUserNotifier.value = User.fromJson(user);
    }
  }

  Future<void> changeUsername(String newUsername) async {
    final result = await _request(
      '$_path/preferences/username.json',
      method: 'PUT',
      data: {'new_username': newUsername},
    );
    final updated = result['username'];
    if (updated is! String || updated.isEmpty) {
      throw const FormatException('水源未返回更新后的用户名，请刷新核对。');
    }
    username = updated;
    final cached = PreloadedDataService().currentUserSync;
    if (cached?['id'] == userId) {
      cached!['username'] = updated;
    }
  }

  Future<Map<String, dynamic>> revealEmails() => _request('$_path/emails.json');
  Future<void> requestEmail(String address, {required bool add}) => _request(
    '$_path/preferences/email.json',
    method: add ? 'POST' : 'PUT',
    data: {'email': address},
  );
  Future<void> featureTopic(int? id) => _request(
    id == null
        ? '$_path/clear-featured-topic.json'
        : '$_path/feature-topic.json',
    method: 'PUT',
    data: id == null ? null : {'topic_id': id},
  );
  Future<void> ignore(String name, int? days) => _request(
    '/u/${Uri.encodeComponent(name)}/notification_level.json',
    method: 'PUT',
    data: {
      'notification_level': days == null ? 'normal' : 'ignore',
      'acting_user_id': userId,
      if (days != null)
        'expiring_at': DateTime.now()
            .toUtc()
            .add(Duration(days: days))
            .toIso8601String(),
    },
  );
  Future<Map<String, dynamic>> badges() =>
      _request('/user-badges/${Uri.encodeComponent(username)}.json');
  Future<Map<String, dynamic>> calendar({String method = 'GET'}) =>
      _request('/calendar-subscriptions.json', method: method);
  Future<void> revokeSession(int id) => _request(
    '$_path/preferences/revoke-auth-token.json',
    method: 'POST',
    data: {'token_id': id},
  );
  Future<void> revokeApp(int id) =>
      _request('/user-api-key/revoke.json', method: 'POST', data: {'id': id});
  Future<void> exportArchive() => _request(
    '/export_csv/export_entity.json',
    method: 'POST',
    data: {'entity': 'user_archive'},
  );
  Future<void> pickAvatar(String type, int? id) => _request(
    '$_path/preferences/avatar/pick.json',
    method: 'PUT',
    data: {'type': type, 'upload_id': id},
  );
  Future<Map<String, dynamic>> uploadImage(String path, String type) async =>
      _request(
        '/uploads.json',
        method: 'POST',
        data: FormData.fromMap({
          'upload_type': type,
          'synchronous': true,
          'file': await MultipartFile.fromFile(path),
        }),
      );
  Future<void> background(String key, String url) =>
      _request('$_path.json', method: 'PUT', data: {key: url});
}
