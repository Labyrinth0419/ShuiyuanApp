import 'package:app_icons/app_icons.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fluxdo_render/fluxdo_render.dart';
import 'package:html/parser.dart' as html;
import 'package:shuiyuanapp/l10n/app_localizations.dart';
import 'package:shuiyuanapp/models/topic.dart';
import 'package:shuiyuanapp/services/dynamic_content_suspension_service.dart';
import 'package:shuiyuanapp/services/media/bilibili_playback.dart';
import 'package:shuiyuanapp/services/onebox_video_preview.dart';
import 'package:shuiyuanapp/utils/fluxdo_render_callbacks.dart';
import 'package:shuiyuanapp/utils/shuiyuan_onebox.dart';
import 'package:shuiyuanapp/widgets/content/discourse_html_content/builders/iframe_builder.dart';
import 'package:shuiyuanapp/widgets/content/discourse_html_content/builders/onebox/onebox_base.dart';
import 'package:shuiyuanapp/widgets/media_player/video/bilibili_video_player.dart';

// 样本只保留水源 cooked 的结构，不保存真实帖文、用户资料或签名 URL。
const wechat =
    '<aside class="onebox preview-error"><a href="https://mp.weixin.qq.com/s/example">https://mp.weixin.qq.com/s/example</a><article class="onebox-warning-message">预览失败</article></aside>';
const youtube =
    '<p><a class="onebox" href="https://youtu.be/abcd1234XYZ?t=1m2s&amp;si=unused">https://youtu.be/abcd1234XYZ?t=1m2s&amp;si=unused</a></p>';
const bili =
    '<aside class="onebox allowlistedgeneric" data-onebox-src="https://www.bilibili.com/video/BV1xx411c7mD?p=3&amp;spm_id_from=unused"><header class="source"><a href="https://www.bilibili.com">哔哩哔哩</a></header><article class="onebox-body"><h3><a href="https://www.bilibili.com/video/BV1xx411c7mD">示例视频</a></h3><p>示例简介</p></article></aside>';

Future<void> showPost(
  WidgetTester tester,
  String cooked, {
  VideoPreview? Function(VideoPreviewKey)? lookup,
  Future<BilibiliPlayback?> Function(Uri, CancelToken)? loadBilibili,
}) async {
  final post = Post.fromJson({
    'id': 42,
    'username': 'sample',
    'cooked': cooked,
  });
  final markup = FluxdoRenderCallbacks.preprocessCookedForRender(post);
  final nodes = ParagraphParser().parse(markup);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        oneboxVideoPreviewProvider.overrideWith(
          (ref, key) => lookup?.call(key),
        ),
        bilibiliPlaybackLoaderProvider.overrideWithValue(
          loadBilibili ?? (_, _) async => null,
        ),
      ],
      child: TranslationProvider(
        child: MaterialApp(
          home: Scaffold(
            body: FluxdoRenderCallbacks.forPost(post: post, parsedNodes: nodes)
                .render(
                  cookedHtml: markup,
                  parsedNodes: nodes,
                  selectionEnabled: false,
                ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  test('只提升独行占位，保留前后内容、普通链接和引用', () {
    const link = '<a class="onebox" href="https://example.com/doc">自定义标题</a>';
    final repaired = repairShuiyuanOneboxes(
      '<p>开头<br>$link<br>$link<br>结尾</p>',
    );
    final nodes = html.parseFragment(repaired).children;
    expect(nodes.map((n) => n.localName), ['p', 'aside', 'aside', 'p']);
    expect(nodes.first.text, '开头');
    expect(nodes.last.text, '结尾');
    expect(nodes[1].querySelector('h3')!.text, '自定义标题');
    expect(repairShuiyuanOneboxes(repaired), repaired);
    for (final original in [
      '<p>行内$link</p>',
      '<blockquote><p>$link</p></blockquote>',
      '<pre>$link</pre>',
      '<p><a href="https://example.com">普通链接</a></p>',
      bili,
    ]) {
      expect(repairShuiyuanOneboxes(original), original);
    }
  });
  test('播放器仅接受已知平台的公开视频 URL，保留选集和时间而非追踪参数', () {
    const id = 'abcd1234XYZ';
    for (final url in [
      'https://youtube.com/watch?v=$id',
      'https://m.youtube.com/shorts/$id',
      'https://www.youtube.com/live/$id',
      'https://youtu.be/$id',
    ]) {
      expect(oneboxVideoFor(url)?.player.host, 'www.youtube.com');
    }
    expect(
      oneboxVideoFor(
        'https://www.bilibili.com/video/av123?p=4',
      )?.player.queryParameters,
      {'aid': '123', 'p': '4', 'autoplay': '1'},
    );
    for (final url in [
      'https://youtube.com.example.org/watch?v=$id',
      'https://user@youtube.com/watch?v=$id',
      'https://youtube.com:8080/watch?v=$id',
      'https://youtu.be/no',
      'https://b23.tv/ex',
      'https://www.bilibili.com/read/cv123',
      'javascript:alert(1)',
    ]) {
      expect(oneboxVideoFor(url), isNull, reason: url);
    }
  });
  test('匿名元数据请求只发视频 ID、校验 CDN；重定向不作为成功结果', () async {
    final requests = <RequestOptions>[];
    final client = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            handler.resolve(
              Response(
                requestOptions: options,
                statusCode: requests.length == 3 ? 302 : 200,
                data: options.uri.host == 'www.youtube.com'
                    ? {
                        'title': '标题',
                        'thumbnail_url': 'https://example.org/track',
                      }
                    : {
                        'code': 0,
                        'data': {
                          'title': '标题',
                          'pic': 'http://i0.hdslb.com/a.jpg',
                        },
                      },
              ),
            );
          },
        ),
      );
    addTearDown(client.close);
    const yt = (provider: 'youtube', id: 'abcd1234XYZ');
    expect(await fetchVideoPreview(yt, client, CancelToken()), (
      title: '标题',
      thumbnail: null,
    ));
    expect(requests.single.uri.queryParameters, {
      'url': 'https://www.youtube.com/watch?v=abcd1234XYZ',
      'format': 'json',
    });
    expect(
      requests.single.headers.keys.map((k) => k.toLowerCase()),
      isNot(contains(anyOf('cookie', 'referer', 'authorization'))),
    );
    expect(requests.single.followRedirects, isFalse);
    expect(
      await fetchVideoPreview(
        (provider: 'bilibili', id: 'av123'),
        client,
        CancelToken(),
      ),
      (title: '标题', thumbnail: 'https://i0.hdslb.com/a.jpg'),
    );
    expect(requests.last.uri.host, 'api.bilibili.com');
    expect(requests.last.uri.queryParameters, {'aid': '123'});
    expect(await fetchVideoPreview(yt, client, CancelToken()), isNull);
  });
  testWidgets('完整视频卡不补全，缺标题时才使用匿名结果', (tester) async {
    final calls = <VideoPreviewKey>[];
    VideoPreview? lookup(VideoPreviewKey key) {
      calls.add(key);
      return (title: '公开视频标题', thumbnail: null);
    }

    await showPost(tester, bili, lookup: lookup);
    expect(calls, isEmpty);
    await showPost(tester, youtube, lookup: lookup);
    await tester.pump();
    expect(calls, [(provider: 'youtube', id: 'abcd1234XYZ')]);
    expect(find.text('公开视频标题'), findsOneWidget);
    expect(find.byType(IframeWidget), findsNothing);
  });
  testWidgets('微信错误卡本地显示可读来源和路径，不渲染空卡或播放器', (tester) async {
    await showPost(tester, wechat);
    expect(find.byType(OneboxContainer), findsOneWidget);
    expect(find.text('mp.weixin.qq.com'), findsOneWidget);
    expect(find.text('s / example'), findsOneWidget);
    expect(find.byType(IframeWidget), findsNothing);
  });
  testWidgets('B 站标题在画面上方，移除标题后缀和不可读简介', (tester) async {
    await showPost(
      tester,
      bili
          .replaceFirst('示例视频', '⚡示例视频⚡_哔哩哔哩_bilibili')
          .replaceFirst('示例简介', 'https://www.bilibili.com/'),
    );
    final title = find.text('⚡示例视频⚡');
    expect(title, findsOneWidget);
    expect(
      tester.getCenter(title).dy,
      lessThan(tester.getCenter(find.byIcon(Symbols.play_arrow_rounded)).dy),
    );
    expect(find.text('https://www.bilibili.com/'), findsNothing);
  });

  for (final entry in [
    (youtube, 'YouTube · abcd1234XYZ', 'www.youtube.com', 'start', '62'),
    (bili, '示例视频', 'player.bilibili.com', 'p', '3'),
  ]) {
    testWidgets(
      '${entry.$3} 点击前不创建播放器，点击后保留原页入口',
      (tester) async {
        // 保留 iframe Widget 供断言，但禁止测试启动平台 WebView。
        final lease = DynamicContentSuspensionService.instance.acquire(
          reason: 'Onebox 回归测试不创建原生 WebView',
        );
        addTearDown(lease.release);
        tester.view.physicalSize = const Size(720, 1000);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final requested = <Uri>[];
        await showPost(
          tester,
          entry.$1,
          loadBilibili: (uri, _) async {
            requested.add(uri);
            return null;
          },
        );
        expect(find.text(entry.$2), findsOneWidget);
        expect(find.byType(IframeWidget), findsNothing);
        expect(find.byType(BilibiliVideoPlayer), findsNothing);
        expect(requested, isEmpty);
        if (entry.$1 == bili) expect(find.text('示例简介'), findsOneWidget);
        await tester.tap(find.byIcon(Symbols.play_arrow_rounded));
        await tester.pump();
        await tester.pump();
        if (entry.$1 == bili) {
          expect(find.byType(BilibiliVideoPlayer), findsOneWidget);
          expect(requested.single.queryParameters, {'p': '3'});
        } else {
          expect(requested, isEmpty);
        }
        final iframe = tester.widget<IframeWidget>(find.byType(IframeWidget));
        final url = Uri.parse(iframe.attributes.src);
        expect(url.host, entry.$3);
        expect(url.queryParameters[entry.$4], entry.$5);
        expect(url.queryParameters.containsKey('si'), isFalse);
        expect(url.queryParameters.containsKey('spm_id_from'), isFalse);
        expect(
          find
              .text(entry.$2)
              .evaluate()
              .where(
                (e) => e.findAncestorWidgetOfExactType<IframeWidget>() == null,
              ),
          hasLength(1),
        );
        final document = html.parse(iframe.attributes.videoDocument!);
        final frame = document.querySelectorAll('iframe').single;
        expect(frame.attributes['src'], url.toString());
        expect(
          frame.attributes['referrerpolicy'],
          'strict-origin-when-cross-origin',
        );
        expect(
          frame.attributes['sandbox'],
          isNot(contains('allow-top-navigation')),
        );
        expect(document.querySelector('script'), isNull);
        expect(iframe.userInitiated, isTrue);
      },
      variant: TargetPlatformVariant.only(TargetPlatform.windows),
    );
  }
}
