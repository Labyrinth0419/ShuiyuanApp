import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shuiyuanapp/providers/post_signature_provider.dart';

void main() {
  test('默认不加签名，按账号保存，已追加的签名不会堆叠', () async {
    SharedPreferences.setMockInitialValues({});
    final store = PostSignatureStore(await SharedPreferences.getInstance());
    const body = '正文';
    expect(store.append(42, body), body);
    await store.save(42, (enabled: true, markdown: ' **签名** '));
    final result = store.append(42, body);
    expect(result, '正文\n\n---\n\n**签名**');
    expect(store.append(42, result), result);
    expect(store.append(43, body), body);
    expect(store.append(null, body), body);
    await store.save(42, (enabled: false, markdown: '**签名**'));
    expect(store.append(42, body), body);
    expect(store.read(42).markdown, '**签名**');
  });
}
