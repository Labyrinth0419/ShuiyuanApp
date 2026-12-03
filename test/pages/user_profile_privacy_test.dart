import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/l10n/s.dart';
import 'package:shuiyuanapp/models/user.dart';
import 'package:shuiyuanapp/pages/user_profile_page.dart';
import 'package:shuiyuanapp/providers/core_providers.dart';
import 'package:shuiyuanapp/providers/theme_provider.dart';
import 'package:shuiyuanapp/services/discourse/discourse_service.dart';
import 'package:shuiyuanapp/services/local_notification_service.dart';
import 'package:shuiyuanapp/widgets/common/error_view.dart';

class _Viewer extends CurrentUserNotifier {
  @override
  Future<User?> build() async => null;
}

void main() {
  for (final (label, basicStatus, summaryStatus, kind, hidden) in [
    ('基本资料可见、摘要不可见', 200, 404, 'not_found', true),
    ('不存在的用户不是隐私状态', 404, 404, 'not_found', false),
    ('摘要服务异常不是隐私状态', 200, 500, 'server_error', false),
    ('非站点 not_found 的 404 仍是错误', 200, 404, 'other', false),
  ]) {
    testWidgets(label, (tester) async {
      const username = '测试.用户';
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final requests = <String>[];
      final stub = InterceptorsWrapper(
        onRequest: (r, h) {
          requests.add(r.path);
          final isSummary = r.path.endsWith('/summary.json');
          final status = isSummary ? summaryStatus : basicStatus;
          final response = Response(
            requestOptions: r,
            statusCode: status,
            data: status == 200
                ? {
                    'user': {'id': 42, 'username': username},
                  }
                : {'error_type': kind},
          );
          if (status == 200) {
            h.resolve(response);
          } else {
            h.reject(
              DioException(
                requestOptions: r,
                response: response,
                type: DioExceptionType.badResponse,
              ),
            );
          }
        },
      );
      final dio = DiscourseService().dio;
      dio.interceptors.insert(0, stub);
      addTearDown(() => dio.interceptors.remove(stub));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserProvider.overrideWith(_Viewer.new),
            sharedPreferencesProvider.overrideWithValue(prefs),
          ],
          child: TranslationProvider(
            child: MaterialApp(
              navigatorKey: navigatorKey,
              home: const UserProfilePage(
                username: username,
                embeddedMode: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(S.current.userProfile_hidden),
        hidden ? findsOneWidget : findsNothing,
      );
      expect(find.byType(ErrorView), hidden ? findsNothing : findsOneWidget);
      expect(find.text(username), findsOneWidget);
      expect(
        requests,
        unorderedEquals(['/u/$username.json', '/u/$username/summary.json']),
      );
    });
  }
}
