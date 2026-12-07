import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/models/category.dart';
import 'package:shuiyuanapp/pages/category_topics_page.dart';
import 'package:shuiyuanapp/pages/tag_topics_page.dart';
import 'package:shuiyuanapp/providers/category_provider.dart';
import 'package:shuiyuanapp/utils/link_launcher.dart';
import 'package:shuiyuanapp/widgets/layout/home_workspace_scope.dart';

class _Observer extends NavigatorObserver {
  late Route<dynamic> latest;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    latest = route;
  }
}

void main() {
  for (final dual in [false, true]) {
    for (final tag in [true, false]) {
      testWidgets('${dual ? '双栏' : '单栏'}中的${tag ? '标签' : '分区'}链接走原生导航', (
        tester,
      ) async {
        final observer = _Observer();
        final cat = Category(
          id: 42,
          name: '其他',
          slug: 'other',
          color: '000000',
          textColor: 'ffffff',
        );
        late BuildContext context;
        String? shown;
        final body = Builder(
          builder: (ctx) {
            context = ctx;
            return const SizedBox();
          },
        );
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              categoriesProvider.overrideWith((ref) async => [cat]),
            ],
            child: MaterialApp(
              navigatorObservers: [observer],
              home: dual
                  ? HomeWorkspaceScope(
                      onShowFeed: () {},
                      onShowCategory: (c) => shown = c.slug,
                      onShowTag: (t) => shown = t,
                      child: body,
                    )
                  : body,
            ),
          ),
        );
        final before = observer.latest;
        await launchContentLink(context, tag ? '/tag/nsfw/12' : '/c/other/42');
        if (dual) {
          expect(observer.latest, same(before));
          expect(shown, tag ? 'nsfw' : 'other');
        } else {
          final destination = (observer.latest as MaterialPageRoute).builder(
            context,
          );
          if (tag) {
            expect((destination as TagTopicsPage).tagName, 'nsfw');
          } else {
            expect((destination as CategoryTopicsPage).category, same(cat));
          }
        }
      });
    }
  }
}
