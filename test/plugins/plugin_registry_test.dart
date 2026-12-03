import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/models/topic.dart';
import 'package:shuiyuanapp/plugins/plugins.dart';
import 'package:shuiyuanapp/utils/link_launcher.dart';

class _Plugin extends SitePlugin {
  const _Plugin(
    this.id, {
    this.apiVersion = 1,
    this.hooks = const {
      PluginHook.beforeReplySubmit,
      PluginHook.composerMinPostLength,
      PluginHook.postContent,
      PluginHook.linkNavigation,
    },
    this.minimum,
    this.content,
    this.submit,
    this.link,
  });

  @override
  final String id;
  final int apiVersion;
  final Set<PluginHook> hooks;
  final int Function(int)? minimum;
  final String Function(String)? content;
  final Future<bool> Function(ReplySubmitContext)? submit;
  final Future<String?> Function(LinkNavigationContext)? link;

  @override
  PluginManifest get manifest => PluginManifest(
    id: id,
    name: id,
    version: '1.0.0',
    apiVersion: apiVersion,
    hooks: hooks,
  );

  @override
  int composerMinPostLength(int value, ComposerMinLengthContext context) =>
      minimum?.call(value) ?? value;

  @override
  String transformPostContent(String html, PostContentContext context) =>
      content?.call(html) ?? html;

  @override
  Future<bool> beforeReplySubmit(ReplySubmitContext context) async =>
      submit == null ? true : await submit!(context);

  @override
  Future<String?> beforeOpenLink(LinkNavigationContext context) async =>
      link == null ? context.url : await link!(context);
}

const _lengthContext = ComposerMinLengthContext(
  isFirstPost: false,
  isPrivateMessage: false,
  isPmWithNonHumanUser: false,
  maxPostLength: 1000,
);

void main() {
  setUp(PluginRegistry.clearInstalledPlugins);
  tearDown(PluginRegistry.clearInstalledPlugins);

  test('默认不启用旧站插件，描述与状态快照不可修改', () {
    expect(PluginRegistry.plugins, isEmpty);
    final hooks = <PluginHook>{PluginHook.postContent};
    final manifest = PluginManifest(
      id: 'test',
      name: '测试',
      version: '1.0.0',
      hooks: hooks,
    );
    hooks.clear();
    expect(manifest.hooks, {PluginHook.postContent});
    expect(() => manifest.hooks.clear(), throwsUnsupportedError);
    PluginRegistry.register(const _Plugin('test'));
    expect(PluginRegistry.installedPlugins.single.manifest.apiVersion, 1);
    expect(() => PluginRegistry.plugins.clear(), throwsUnsupportedError);
  });

  test('描述可供市场序列化，未知 hook 和畸形字段明确拒绝', () {
    final input = PluginManifest(
      id: 'test',
      name: '测试',
      version: '1.0.0',
      hooks: {PluginHook.linkNavigation},
    );
    expect(PluginManifest.fromJson(input.toJson()).toJson(), input.toJson());
    expect(
      () => PluginManifest.fromJson({
        ...input.toJson(),
        'hooks': ['unknown'],
      }),
      throwsFormatException,
    );
    expect(
      () => PluginManifest.fromJson({...input.toJson(), 'apiVersion': '1'}),
      throwsFormatException,
    );
  });

  test('重复标识、不兼容版本与非法标识在注册时拒绝', () {
    PluginRegistry.register(const _Plugin('test'));
    expect(
      () => PluginRegistry.register(const _Plugin('test')),
      throwsStateError,
    );
    expect(
      () => PluginRegistry.register(const _Plugin('future', apiVersion: 2)),
      throwsArgumentError,
    );
    expect(
      () => PluginRegistry.register(const _Plugin('../bad')),
      throwsArgumentError,
    );
    expect(PluginRegistry.plugins, hasLength(1));
  });

  test('注册、启停、卸载通知宿主，只有声明的 hook 执行', () {
    var changes = 0;
    void listener() => changes++;
    PluginRegistry.changes.addListener(listener);
    addTearDown(() => PluginRegistry.changes.removeListener(listener));
    PluginRegistry.register(_Plugin('first', minimum: (value) => value + 1));
    PluginRegistry.register(_Plugin('second', minimum: (value) => value * 2));
    PluginRegistry.register(
      _Plugin('inactive', hooks: const {}, minimum: (_) => 999),
    );
    expect(PluginRegistry.resolveMinPostLength(10, _lengthContext), 22);
    PluginRegistry.setEnabled('first', false);
    expect(PluginRegistry.resolveMinPostLength(10, _lengthContext), 20);
    expect(PluginRegistry.installedPlugins.first.enabled, isFalse);
    PluginRegistry.setEnabled('first', true);
    expect(PluginRegistry.unregister('second'), isTrue);
    expect(PluginRegistry.unregister('second'), isFalse);
    expect(PluginRegistry.resolveMinPostLength(10, _lengthContext), 11);
    expect(changes, 6);
  });

  test('正文 hook 接入帖子解析，但不改写原始响应', () {
    PluginRegistry.register(
      _Plugin('decorate', content: (html) => '$html<p>本地提示</p>'),
    );
    final json = <String, dynamic>{
      'id': 1,
      'username': 'test_user',
      'topic_id': 10,
      'cooked': '<p>原始正文</p>',
      'raw': '原始正文',
      'post_number': 1,
      'created_at': '2026-10-13T00:00:00.000Z',
    };
    expect(Post.fromJson(json).cooked, '<p>原始正文</p><p>本地提示</p>');
    expect(json['cooked'], '<p>原始正文</p>');
    expect(json['raw'], '原始正文');
    PluginRegistry.setEnabled('decorate', false);
    expect(Post.fromJson(json).cooked, '<p>原始正文</p>');
  });

  test('变换失败保留上一结果，诊断不泄漏异常中的正文', () {
    final errors = <FlutterErrorDetails>[];
    final previous = FlutterError.onError;
    FlutterError.onError = errors.add;
    addTearDown(() => FlutterError.onError = previous);
    PluginRegistry.register(
      _Plugin(
        'bad',
        minimum: (_) => -1,
        content: (_) => throw StateError('机密正文不应进入诊断'),
      ),
    );
    PluginRegistry.register(_Plugin('good', minimum: (value) => value + 2));
    expect(PluginRegistry.resolveMinPostLength(10, _lengthContext), 12);
    expect(
      PluginRegistry.transformPostContent(
        '正文',
        const PostContentContext(postId: 1, username: 'test_user'),
      ),
      '正文',
    );
    expect(errors, hasLength(2));
    expect(errors.last.exception.toString(), isNot(contains('机密正文')));
  });

  testWidgets('回复提交异常时阻止提交，不放行后续插件', (tester) async {
    BuildContext? context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    final previous = FlutterError.onError;
    FlutterError.onError = (_) {};
    addTearDown(() => FlutterError.onError = previous);
    var called = false;
    PluginRegistry.register(
      _Plugin('bad', submit: (_) async => throw StateError('失败')),
    );
    PluginRegistry.register(
      _Plugin(
        'later',
        submit: (_) async {
          called = true;
          return true;
        },
      ),
    );
    expect(
      await PluginRegistry.runBeforeReplySubmit(
        ReplySubmitContext(
          context: context!,
          topic: const TopicPluginContext(topicId: 1),
          isEditing: false,
          isPrivateMessage: false,
        ),
      ),
      isFalse,
    );
    expect(called, isFalse);
  });

  testWidgets('异步 hook 使用调用开始时的插件快照', (tester) async {
    BuildContext? context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    final calls = <String>[];
    PluginRegistry.register(
      _Plugin(
        'first',
        submit: (_) async {
          calls.add('first');
          PluginRegistry.setEnabled('second', false);
          return true;
        },
      ),
    );
    PluginRegistry.register(
      _Plugin(
        'second',
        submit: (_) async {
          calls.add('second');
          return true;
        },
      ),
    );
    final input = ReplySubmitContext(
      context: context!,
      topic: const TopicPluginContext(topicId: 1),
      isEditing: false,
      isPrivateMessage: false,
    );
    expect(await PluginRegistry.runBeforeReplySubmit(input), isTrue);
    expect(calls, ['first', 'second']);
    calls.clear();
    expect(await PluginRegistry.runBeforeReplySubmit(input), isTrue);
    expect(calls, ['first']);
  });

  testWidgets('内容链接可取消，改写后仍拒绝脚本 URL', (tester) async {
    BuildContext? context;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (value) {
            context = value;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    var opened = false;
    PluginRegistry.register(_Plugin('cancel', link: (_) async => null));
    await launchContentLink(
      context!,
      '/t/123',
      onInternalLinkTap: (_, _, _) => opened = true,
    );
    expect(opened, isFalse);
    PluginRegistry.unregister('cancel');
    PluginRegistry.register(
      _Plugin('script', link: (_) async => 'javascript:alert(1)'),
    );
    await launchContentLink(
      context!,
      '/t/123',
      onInternalLinkTap: (_, _, _) => opened = true,
    );
    expect(opened, isFalse);
    expect(isInternalUrlString('//evil.example/t/123'), isFalse);
    expect(isInternalUrlString('//shuiyuan.sjtu.edu.cn/t/123'), isTrue);
  });
}
