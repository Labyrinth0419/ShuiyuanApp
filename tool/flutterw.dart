import 'dart:io';

import '_workspace_cli.dart';

const _commandsRequiringAppPrep = {'run', 'build', 'drive'};
const _commandsRequiringTestPrep = {'test'};

Future<void> main(List<String> args) async {
  enterWorkspaceRoot();

  if (args.isEmpty) {
    stderr.writeln('用法: dart tool/flutterw.dart <flutter args...>');
    exit(64);
  }

  final command = _firstFlutterCommand(args);
  if (command != null && _commandsRequiringAppPrep.contains(command)) {
    await runOrExit(
      title: '执行项目预处理',
      executable: Platform.resolvedExecutable,
      arguments: const ['tool/project_prep.dart', 'app'],
    );
  } else if (command != null && _commandsRequiringTestPrep.contains(command)) {
    await runOrExit(
      title: '执行测试预处理',
      executable: Platform.resolvedExecutable,
      arguments: const ['tool/project_prep.dart', 'test'],
    );
  }

  await runFlutterOrExit(
    title: '执行 flutter ${args.join(' ')}',
    arguments: args,
  );
}

String? _firstFlutterCommand(List<String> args) {
  for (final arg in args) {
    if (!arg.startsWith('-')) {
      return arg;
    }
  }
  return null;
}
