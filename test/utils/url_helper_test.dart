import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/services/discourse/discourse_service.dart';
import 'package:shuiyuanapp/utils/url_helper.dart';

void main() {
  setUp(() {
    UrlHelper.debugSetOverrides(
      baseUri: '',
      cdnUrl: 'https://cdn.example.com',
      s3CdnUrl: 'https://cdn3.example.com',
      s3BaseUrl: '//uploads.example.com',
    );
  });

  tearDown(() {
    UrlHelper.debugClearOverrides();
  });

  group('UrlHelper.resolveUrl', () {
    test('keeps internal page links on origin host', () {
      expect(
        UrlHelper.resolveUrl('/t/topic-slug/123'),
        'https://shuiyuan.sjtu.edu.cn/t/topic-slug/123',
      );
    });

    test('keeps relative upload paths on origin host', () {
      expect(
        UrlHelper.resolveUrl('/uploads/short-url/test.pdf'),
        'https://shuiyuan.sjtu.edu.cn/uploads/short-url/test.pdf',
      );
      expect(
        UrlHelper.resolveUrl('/uploads/default/optimized/1X/test_2_690x200.png'),
        'https://shuiyuan.sjtu.edu.cn/uploads/default/optimized/1X/test_2_690x200.png',
      );
    });

    test('adds discourse baseUri for relative internal links', () {
      UrlHelper.debugSetOverrides(
        baseUri: '/forum',
        cdnUrl: 'https://cdn.example.com',
        s3CdnUrl: 'https://cdn3.example.com',
        s3BaseUrl: '//uploads.example.com',
      );

      expect(
        UrlHelper.resolveUrl('/t/topic-slug/123'),
        'https://shuiyuan.sjtu.edu.cn/forum/t/topic-slug/123',
      );
      expect(
        UrlHelper.resolveUrl('/forum/t/topic-slug/123'),
        'https://shuiyuan.sjtu.edu.cn/forum/t/topic-slug/123',
      );
      expect(
        UrlHelper.resolveUrl('/'),
        'https://shuiyuan.sjtu.edu.cn/forum',
      );
    });

    test('does not rewrite protocol-relative S3 URL when not using CDN helper', () {
      expect(
        UrlHelper.resolveUrl('//uploads.example.com/original/1X/test.png'),
        'https://uploads.example.com/original/1X/test.png',
      );
    });
  });

  group('UrlHelper.resolveUrlWithCdn', () {
    test('水源受保护表情始终从 HTTPS 原站加载，并去掉重复的存储前缀', () {
      const path = '/secure-uploads/original/4X/example.png';
      const origin = 'https://shuiyuan.sjtu.edu.cn';
      for (final url in [
        'http://shuiyuan.sjtu.edu.cn/secure-uploads$path',
        '/secure-uploads$path', path, '$origin$path',
      ]) {
        expect(UrlHelper.resolveUrlWithCdn(url), '$origin$path');
      }
      const external = 'https://example.org/secure-uploads$path';
      expect(UrlHelper.resolveUrlWithCdn(external), external);
    });

    test('uses CDN for relative media paths', () {
      expect(
        UrlHelper.resolveUrlWithCdn('/uploads/default/optimized/1X/test_2_690x200.png'),
        'https://cdn.example.com/uploads/default/optimized/1X/test_2_690x200.png',
      );
      expect(
        UrlHelper.resolveUrlWithCdn('/images/emoji/twitter/smile.png?v=12'),
        'https://cdn.example.com/images/emoji/twitter/smile.png?v=12',
      );
    });

    test('adds discourse baseUri for CDN relative media paths', () {
      UrlHelper.debugSetOverrides(
        baseUri: '/forum',
        cdnUrl: 'https://cdn.example.com',
        s3CdnUrl: 'https://cdn3.example.com',
        s3BaseUrl: '//uploads.example.com',
      );

      expect(
        UrlHelper.resolveUrlWithCdn('/images/emoji/twitter/smile.png?v=12'),
        'https://cdn.example.com/forum/images/emoji/twitter/smile.png?v=12',
      );
      expect(
        UrlHelper.resolveUrlWithCdn('/forum/images/emoji/twitter/smile.png?v=12'),
        'https://cdn.example.com/forum/images/emoji/twitter/smile.png?v=12',
      );
    });

    test('rewrites protocol-relative S3 URL to S3 CDN', () {
      expect(
        UrlHelper.resolveUrlWithCdn('//uploads.example.com/original/1X/test.png'),
        'https://cdn3.example.com/original/1X/test.png',
      );
    });
  });

  group('ResolvedUploadUrl', () {
    test('uses full media URL for images', () {
      final resolved = ResolvedUploadUrl(
        url: '/uploads/default/original/1X/test.png',
        shortPath: '/uploads/short-url/test.png',
      );

      expect(
        resolved.mediaUrl(),
        'https://cdn.example.com/uploads/default/original/1X/test.png',
      );
    });

    test('uses short_path for attachment links', () {
      final resolved = ResolvedUploadUrl(
        url: '/uploads/default/original/1X/test.pdf',
        shortPath: '/uploads/short-url/test.pdf',
      );

      expect(
        resolved.linkUrl(secureUploads: false),
        '/uploads/short-url/test.pdf',
      );
    });

    test('uses full secure URL for secure attachment links', () {
      final resolved = ResolvedUploadUrl(
        url: '/secure-uploads/default/original/1X/test.pdf',
        shortPath: '/uploads/short-url/test.pdf',
      );

      expect(
        resolved.linkUrl(secureUploads: true),
        '/secure-uploads/default/original/1X/test.pdf',
      );
    });
  });
}
