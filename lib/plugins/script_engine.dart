import 'dart:convert';
import 'dart:isolate';

import 'package:jsf/jsf.dart';

/// 一次调用一份上下文，插件不能把上一楼层或上一账号的数据留在全局变量里。
class ScriptEngine {
  static const maxBytes = 128 * 1024;
  static Future<void> _tail = Future.value();

  static Future<String> evaluate(
    String source,
    String? feature,
    List<Map<String, dynamic>> rows,
    Map<String, dynamic> options, {
    bool Function()? current,
  }) {
    // 串行执行，快速滚动时不会同时创建几十个原生引擎。
    final task = _tail.then<String>(
      (_) => current?.call() == false
          ? '[]'
          : _isolated(source, feature, rows, options),
    );
    _tail = task.then<void>((_) {}, onError: (Object _, StackTrace _) {});
    return task;
  }

  static Future<String> _isolated(
    String source,
    String? feature,
    List<Map<String, dynamic>> rows,
    Map<String, dynamic> options,
  ) => Isolate.run(() => _evaluate(source, feature, rows, options));

  static String _evaluate(
    String source,
    String? feature,
    List<Map<String, dynamic>> rows,
    Map<String, dynamic> options,
  ) {
    final js = JsRuntime(
      options: const JsRuntimeOptions(
        timeout: Duration(milliseconds: 100),
        memoryLimitBytes: 8 << 20,
        maxStackSizeBytes: 256 << 10,
      ),
    );
    try {
      js.execInitScript(r'''
        'use strict';
        for (const k of ['setTimeout','setInterval','clearTimeout','clearInterval','queueMicrotask','console','Atomics','SharedArrayBuffer']) delete globalThis[k];
        let registered;
        const Shuiyuan = Object.freeze({register(definition) {
          if (registered) throw Error('只能注册一次');
          registered = definition;
        }});
        const encodeResult = JSON.stringify.bind(JSON);
      ''');
      js.execInitScript(source);
      // 只允许字符串跨越 FFI，绝不将插件返回的任意对象递归转换成 Dart 对象。
      final expression = feature == null
          ? '''(() => {
        const {id, name, version, apiVersion, features} = registered;
        if (!Array.isArray(features) || features.length > 32) throw Error();
        return {id,name,version,apiVersion,features:features.map(f => {
          if (typeof f.render !== 'function') throw Error();
          const {id,title,group,hook,enabledByDefault,options,topicId} = f;
          return {id,title,group,hook,enabledByDefault,options,topicId};
        })};
      })()'''
          : '''(() => {
        const f = registered.features.find(f => f.id === ${jsonEncode(feature)});
        const options = ${jsonEncode(options)};
        return ${jsonEncode(rows)}.map(row => {
          const s = f.render(row, options);
          if (s == null) return '';
          if (typeof s === 'string' && s.length <= 8192) return s;
          if (f.hook === 'autoExpandLikes' && Number.isSafeInteger(s)) return s;
          if (f.hook === 'retortUsersLabel' && Array.isArray(s.usernames)) {
            return {usernames:s.usernames, separator:s.separator, collapsible:s.collapsible, expanded:s.expanded};
          }
          throw Error();
        });
      })()''';
      final value = js.eval(
        '(() => {const s = encodeResult($expression); if (typeof s !== "string" || s.length > 131072) throw Error(); return s;})()',
      );
      return value as String;
    } catch (_) {
      throw const FormatException('脚本执行失败：请检查注册格式、返回值或执行时限。');
    } finally {
      js.dispose();
    }
  }
}
