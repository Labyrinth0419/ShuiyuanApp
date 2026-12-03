import 'package:flutter_test/flutter_test.dart';
import 'package:shuiyuanapp/services/upload_policy.dart';

void main() {
  test('水源默认图片 20MB、附件 200MB，支持 API 数字字符串', () {
    expect(const UploadPolicy(null).maxImageBytes, 20 * 1024 * 1024);
    expect(const UploadPolicy(null).maxAttachmentBytes, 200 * 1024 * 1024);
    const policy = UploadPolicy({
      'max_image_size_kb': 20480,
      'max_attachment_size_kb': '204800',
    });
    expect(policy.maxImageBytes, 20 * 1024 * 1024);
    expect(policy.maxAttachmentBytes, 200 * 1024 * 1024);
    expect(
      const UploadPolicy({'max_attachment_size_kb': -1}).maxAttachmentBytes,
      200 * 1024 * 1024,
    );
  });

  test('媒体保持真实扩展名，拒绝不支持的格式', () {
    const policy = UploadPolicy({'authorized_extensions': ' mp3 |.mp4|flac '});
    expect(policy.mediaFilename(r'C:\media\audio.mp3'), 'audio.mp3');
    expect(policy.mediaFilename('/tmp/video.MP4'), 'video.MP4');
    expect(policy.mediaFilename('/tmp/voice.m4a'), 'voice.mp4');
    expect(
      () => policy.mediaFilename('/tmp/video.webm'),
      throwsFormatException,
    );
    expect(() => policy.mediaFilename('/tmp/file.xz'), throwsFormatException);
  });

  test('管理员附加白名单不影响普通用户，通配符与未加载设置不臆造限制', () {
    const settings = {
      'authorized_extensions': 'mp3|mp4',
      'authorized_extensions_for_staff': 'webm',
    };
    expect(
      () => const UploadPolicy(settings).mediaFilename('a.webm'),
      throwsFormatException,
    );
    expect(
      const UploadPolicy(settings, isStaff: true).mediaFilename('a.webm'),
      'a.webm',
    );
    expect(
      const UploadPolicy({
        'authorized_extensions': '*',
      }).mediaFilename('a.webm'),
      'a.webm',
    );
    expect(const UploadPolicy(null).mediaFilename('a.mp4'), 'a.mp4');
  });
}
