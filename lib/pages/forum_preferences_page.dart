import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:m3e_ui/m3e_ui.dart';

import '../models/forum_preferences.dart';
import '../services/forum_preferences_api.dart';
import '../utils/time_utils.dart';
import '../utils/url_helper.dart';
import '../widgets/common/cached_image.dart';
import '../widgets/common/smart_avatar.dart';

class ForumPreferencesPage extends StatefulWidget {
  const ForumPreferencesPage({super.key, required this.api});

  final ForumPreferencesApi api;

  @override
  State<ForumPreferencesPage> createState() => _ForumPreferencesPageState();
}

class _ForumPreferencesPageState extends State<ForumPreferencesPage> {
  ForumPreferencesApi get api => widget.api;
  ForumPreferences? prefs;
  ForumPrefSection section = ForumPrefSection.account;
  final edits = <String, dynamic>{};
  Map<String, dynamic>? schedule, emails, feeds;
  Future<String?>? _cardBackground;
  bool? subscribed;
  bool busy = true;
  String? error;

  bool get dirty => edits.isNotEmpty || schedule != null;

  @override
  void initState() {
    super.initState();
    _run(_load);
  }

  Future<void> _load() async {
    final p = await api.load();
    if (!mounted) return;
    if (!p.sections.contains(section)) section = ForumPrefSection.account;
    _cardBackground = null;
    prefs = p;
    if (section == ForumPrefSection.account &&
        p.settings['enable_badges'] == true) {
      p.user['badges'] = (await api.badges())['badges'];
    }
    if (section == ForumPrefSection.calendar) {
      subscribed = (await api.calendar())['has_subscription'] as bool;
    }
  }

  Future<void> _run(Future<void> Function() task) async {
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await task();
    } catch (e) {
      if (mounted) error = _errorMessage(e);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  String _errorMessage(Object e) {
    if (e is FormatException) return e.message;
    if (e is DioException) {
      final data = e.response?.data;
      if (data is Map &&
          data['errors'] is List &&
          (data['errors'] as List).isNotEmpty) {
        return (data['errors'] as List).join('\n');
      }
      if (e.response?.statusCode == 403 || e.response?.statusCode == 401) {
        return '水源未授权此操作，请核对登录状态。';
      }
    }
    return '请求未完成，请检查网络后重试。';
  }

  Future<bool> _confirm(
    String title,
    String action, {
    String? content,
    bool destructive = false,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (ctx) {
          final colorScheme = Theme.of(ctx).colorScheme;
          return AlertDialog(
            title: Text(title),
            content: content == null ? null : Text(content),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('取消'),
              ),
              FilledButton(
                style: destructive
                    ? FilledButton.styleFrom(
                        backgroundColor: colorScheme.error,
                        foregroundColor: colorScheme.onError,
                      )
                    : null,
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(action),
              ),
            ],
          );
        },
      ) ==
      true;

  Future<bool> _canLeave() async =>
      !dirty || await _confirm('放弃本页未保存的更改？', '放弃', destructive: true);

  Future<void> _select(ForumPrefSection next) async {
    if (next == section || busy || !await _canLeave() || !mounted) return;
    setState(() {
      section = next;
      edits.clear();
      schedule = null;
      error = null;
      feeds = null;
      emails = null;
    });
    if (next == ForumPrefSection.calendar) await _run(_load);
  }

  Object? _value(String key) =>
      edits.containsKey(key) ? edits[key] : prefs!.value(key);

  void _edit(String key, Object? value) => setState(() {
    final original = prefs!.value(key);
    if (original == value ||
        (original == null && value == '') ||
        (original is List && value is List && listEquals(original, value))) {
      edits.remove(key);
    } else {
      edits[key] = value;
    }
  });

  Future<void> _save() => _run(() async {
    await api.save(prefs!, section, edits, schedule: schedule);
    if (!mounted) return;
    edits.clear();
    schedule = null;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('已保存到水源账号')));
    prefs = null;
    await _load();
  });

  Future<void> _changeUsername() async {
    final next = await _text('修改用户名', api.username);
    if (next == null || next.isEmpty || next == api.username || !mounted) {
      return;
    }
    if (!await _confirm(
      '确认修改用户名？',
      '确认修改',
      content: '将用户名从 @${api.username} 修改为 @$next，修改后 180 天内无法再次更改。',
    )) {
      return;
    }
    if (!mounted) return;
    await _run(() async {
      await api.changeUsername(next);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('用户名已修改为 @${api.username}')));
      prefs = null;
      await _load();
    });
  }

  IconData _sectionIcon(ForumPrefSection s) => switch (s) {
    ForumPrefSection.account => Icons.manage_accounts_rounded,
    ForumPrefSection.profile => Icons.badge_outlined,
    ForumPrefSection.emails => Icons.mail_outline_rounded,
    ForumPrefSection.notifications => Icons.notifications_none_rounded,
    ForumPrefSection.tracking => Icons.visibility_outlined,
    ForumPrefSection.interface => Icons.tune_rounded,
    ForumPrefSection.users => Icons.group_outlined,
    ForumPrefSection.security => Icons.shield_outlined,
    ForumPrefSection.chat => Icons.chat_bubble_outline_rounded,
    ForumPrefSection.calendar => Icons.calendar_month_outlined,
    ForumPrefSection.navigation => Icons.explore_outlined,
    ForumPrefSection.rewind => Icons.history_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = prefs;

    return PopScope(
      canPop: !dirty && !busy,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && !busy && await _canLeave() && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('水源账号设置'),
          actions: [
            if (p != null)
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton.tonal(
                  onPressed: dirty && !busy ? _save : null,
                  style: FilledButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: const Text('保存'),
                ),
              ),
          ],
          bottom: busy
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(2),
                  child: LinearProgressIndicator(minHeight: 2),
                )
              : null,
        ),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  if (p != null) _buildSectionNav(theme, scheme, p),
                  if (error != null) _buildErrorBanner(theme, scheme),
                  if (p == null && busy)
                    const Expanded(
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (p != null)
                    Expanded(
                      child: AbsorbPointer(
                        absorbing: busy,
                        child: ListView(
                          key: ValueKey(section),
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                          children: _buildSectionBody(theme, scheme, p),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 顶部横向分区胶囊导航，避免将常用分区隐藏在折叠菜单中。
  Widget _buildSectionNav(
    ThemeData theme,
    ColorScheme scheme,
    ForumPreferences p,
  ) {
    final sections = p.sections.toList();
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            for (var i = 0; i < sections.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _buildSectionChip(theme, scheme, sections[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSectionChip(
    ThemeData theme,
    ColorScheme scheme,
    ForumPrefSection s,
  ) {
    final selected = s == section;
    return Material(
      color: selected
          ? scheme.secondaryContainer
          : scheme.surfaceContainerHighest.withValues(alpha: 0.45),
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: busy ? null : () => _select(s),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                _sectionIcon(s),
                size: 16,
                color: selected
                    ? scheme.onSecondaryContainer
                    : scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                s.title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: selected
                      ? scheme.onSecondaryContainer
                      : scheme.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(ThemeData theme, ColorScheme scheme) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.errorContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: scheme.onErrorContainer,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onErrorContainer,
                ),
              ),
            ),
            TextButton(
              onPressed: busy ? null : () => _run(_load),
              style: TextButton.styleFrom(
                foregroundColor: scheme.onErrorContainer,
                visualDensity: VisualDensity.compact,
              ),
              child: const Text('刷新'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.primary),
          const SizedBox(width: 8),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroup(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required List<Widget> items,
  }) {
    if (items.isEmpty) return const [];
    return [
      _buildSectionHeader(theme, title, icon),
      SegmentedCardGroup(children: items),
      const SizedBox(height: 20),
    ];
  }

  List<Widget> _buildSectionBody(
    ThemeData theme,
    ColorScheme scheme,
    ForumPreferences p,
  ) {
    final fields = [for (final f in p.fields(section)) _field(theme, f)];
    final body = <Widget>[];

    if (section == ForumPrefSection.account) {
      body.add(_buildAccountHeaderCard(theme, scheme, p));
      body.add(const SizedBox(height: 20));
      final identityItems = <Widget>[
        _usernameTile(theme, p),
        ...fields,
        ..._accountIdentity(theme, p),
      ];
      body.addAll(
        _buildGroup(
          theme,
          title: '身份与头像',
          icon: Icons.person_outline_rounded,
          items: identityItems,
        ),
      );
      body.addAll(
        _buildGroup(
          theme,
          title: '邮箱与绑定',
          icon: Icons.alternate_email_rounded,
          items: _accountEmails(theme, p).toList(),
        ),
      );
      body.addAll(
        _buildGroup(
          theme,
          title: '数据归档',
          icon: Icons.download_outlined,
          items: [_accountExportTile(theme)],
        ),
      );
    } else if (section == ForumPrefSection.profile) {
      body.addAll(
        _buildGroup(
          theme,
          title: '个人资料',
          icon: Icons.badge_outlined,
          items: fields,
        ),
      );
      body.addAll(
        _buildGroup(
          theme,
          title: '展示与背景',
          icon: Icons.wallpaper_rounded,
          items: _profileActions(theme, p).toList(),
        ),
      );
    } else if (section == ForumPrefSection.notifications) {
      body.addAll(
        _buildGroup(
          theme,
          title: '通知偏好',
          icon: Icons.notifications_none_rounded,
          items: fields,
        ),
      );
      if (p.user['user_notification_schedule'] is Map) {
        body.addAll(
          _buildGroup(
            theme,
            title: '通知时段',
            icon: Icons.schedule_rounded,
            items: _schedule(theme, p).toList(),
          ),
        );
      }
    } else if (section == ForumPrefSection.users) {
      body.addAll(
        _buildGroup(
          theme,
          title: '用户屏蔽与私信',
          icon: Icons.group_outlined,
          items: fields,
        ),
      );
      if (p.user['can_ignore_users'] == true) {
        body.addAll(
          _buildGroup(
            theme,
            title: '忽略名单',
            icon: Icons.person_off_outlined,
            items: _ignored(theme, p).toList(),
          ),
        );
      }
    } else if (section == ForumPrefSection.security) {
      body.addAll(
        _buildGroup(
          theme,
          title: '安全选项',
          icon: Icons.shield_outlined,
          items: fields,
        ),
      );
      body.addAll(
        _buildGroup(
          theme,
          title: '登录设备',
          icon: Icons.devices_rounded,
          items: _securityDevices(theme, p).toList(),
        ),
      );
      body.addAll(
        _buildGroup(
          theme,
          title: '已授权应用',
          icon: Icons.vpn_key_outlined,
          items: _securityApps(theme, p).toList(),
        ),
      );
    } else if (section == ForumPrefSection.calendar) {
      body.addAll(
        _buildGroup(
          theme,
          title: '私人日历订阅',
          icon: Icons.calendar_month_outlined,
          items: _calendar(theme).toList(),
        ),
      );
    } else {
      body.addAll(
        _buildGroup(
          theme,
          title: section.title,
          icon: _sectionIcon(section),
          items: fields,
        ),
      );
    }

    return body;
  }

  String? _avatarUrl(ForumPreferences p) {
    final template = (p.user['avatar_template'] as String?)?.trim();
    if (template == null || template.isEmpty) return null;
    return UrlHelper.resolveUrlWithCdn(template.replaceAll('{size}', '120'));
  }

  Widget _buildAccountHeaderCard(
    ThemeData theme,
    ColorScheme scheme,
    ForumPreferences p,
  ) {
    final displayName = (p.user['name'] as String?)?.trim();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: scheme.outlineVariant.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          SmartAvatar(
            radius: 22,
            imageUrl: _avatarUrl(p),
            fallbackText: api.username,
            backgroundColor: scheme.primaryContainer,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName != null && displayName.isNotEmpty
                      ? displayName
                      : '@${api.username}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '@${api.username} · 修改后同步到水源网页',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (dirty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: scheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '未保存',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onTertiaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _field(ThemeData theme, ForumPrefField f) {
    final scheme = theme.colorScheme;
    final v = _value(f.key);
    switch (f.editor) {
      case PrefEditor.toggle:
        return SwitchListTile(
          title: Text(f.label),
          value: v == true,
          onChanged: (value) => _edit(f.key, value),
        );
      case PrefEditor.choice:
        return ListTile(
          title: Text(f.label),
          subtitle: Text(
            f.choices[v] ?? (v == null || v == '' ? '未设置' : '$v'),
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: scheme.onSurfaceVariant,
          ),
          onTap: () async {
            final chosen = await _choose(f.label, f.choices, v);
            if (chosen != null && mounted) _edit(f.key, chosen);
          },
        );
      case PrefEditor.categories:
        final ids = (v as List? ?? []).whereType<int>().toList();
        return ListTile(
          title: Text(f.label),
          subtitle: Text(
            ids.isEmpty ? '无' : ids.map((n) => f.choices[n] ?? '#$n').join('、'),
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: scheme.onSurfaceVariant,
          ),
          onTap: () async {
            final picked = ids.toSet();
            final result = await showDialog<List<int>>(
              context: context,
              builder: (ctx) => StatefulBuilder(
                builder: (_, update) => AlertDialog(
                  title: Text(f.label),
                  content: SizedBox(
                    width: 420,
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final e in {
                          ...f.choices,
                          for (final id in ids)
                            if (!f.choices.containsKey(id)) id: '#$id',
                        }.entries)
                          CheckboxListTile(
                            value: picked.contains(e.key),
                            title: Text(e.value),
                            onChanged: (checked) => update(() {
                              if (checked == true) {
                                picked.add(e.key as int);
                              } else {
                                picked.remove(e.key);
                              }
                            }),
                          ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('取消'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(ctx, picked.toList()),
                      child: const Text('确定'),
                    ),
                  ],
                ),
              ),
            );
            if (result != null && mounted) _edit(f.key, result);
          },
        );
      default:
        return ListTile(
          title: Text(f.label),
          subtitle: Text(
            v == null || v == '' ? '未设置' : '$v',
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          trailing: Icon(
            Icons.edit_outlined,
            size: 18,
            color: scheme.onSurfaceVariant,
          ),
          onTap: () async {
            final text = await _text(
              f.label,
              v?.toString() ?? '',
              hint: f.editor == PrefEditor.names ? '多个名称用逗号分隔' : null,
              multiline: f.editor == PrefEditor.multiline,
            );
            if (text != null && mounted) _edit(f.key, text);
          },
        );
    }
  }

  Future<Object?> _choose(
    String title,
    Map<Object, String> choices,
    Object? current,
  ) => showDialog<Object>(
    context: context,
    builder: (ctx) {
      final scheme = Theme.of(ctx).colorScheme;
      return SimpleDialog(
        title: Text(title),
        children: [
          for (final e in choices.entries)
            ListTile(
              title: Text(
                e.value,
                style: current == e.key
                    ? TextStyle(
                        color: scheme.primary,
                        fontWeight: FontWeight.w600,
                      )
                    : null,
              ),
              trailing: current == e.key
                  ? Icon(Icons.check_rounded, color: scheme.primary)
                  : null,
              onTap: () => Navigator.pop(ctx, e.key),
            ),
        ],
      );
    },
  );

  Future<String?> _text(
    String title,
    String initial, {
    String? hint,
    bool multiline = false,
  }) async {
    var value = initial;
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextFormField(
          initialValue: initial,
          autofocus: true,
          maxLines: multiline ? 5 : 1,
          decoration: InputDecoration(
            helperText: hint,
            helperMaxLines: 2,
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) => value = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, value.trim()),
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }

  Widget _usernameTile(ThemeData theme, ForumPreferences p) {
    final scheme = theme.colorScheme;
    final canEdit = p.user['can_edit_username'] == true;
    return ListTile(
      title: const Text('用户名'),
      subtitle: Text(
        '@${api.username}',
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      trailing: canEdit
          ? Icon(Icons.edit_outlined, size: 18, color: scheme.onSurfaceVariant)
          : null,
      onTap: canEdit ? _changeUsername : null,
    );
  }

  Iterable<Widget> _accountIdentity(ThemeData theme, ForumPreferences p) sync* {
    final scheme = theme.colorScheme;
    if (p.user['can_edit_name'] != true && p.user['name'] != null) {
      yield ListTile(
        title: const Text('显示名称'),
        subtitle: Text(
          p.user['name'],
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
    }
    if (p.user['can_edit_avatar'] == true) {
      yield ListTile(
        leading: Icon(
          Icons.account_circle_outlined,
          color: scheme.onSurfaceVariant,
        ),
        title: const Text('更换头像'),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: scheme.onSurfaceVariant,
        ),
        onTap: () async {
          final mode = await _choose('更换头像', {
            'system': '使用系统头像',
            if (p.user['can_upload_avatar'] == true) 'upload': '选择图片上传',
            if (p.user['custom_avatar_upload_id'] != null)
              'custom': '使用已有自定义头像',
            if (p.user['gravatar_avatar_upload_id'] != null)
              'gravatar': '使用 Gravatar',
          }, null);
          if (mode == null || !mounted) return;
          await _run(() async {
            int? id = p.user['${mode}_avatar_upload_id'] as int?;
            if (mode == 'upload') {
              final upload = await _pickImage('avatar');
              if (upload == null) return;
              id = upload['id'] as int;
            }
            await api.pickAvatar(
              mode == 'upload' ? 'custom' : mode as String,
              id,
            );
            await _load();
          });
        },
      );
    }
  }

  Iterable<Widget> _accountEmails(ThemeData theme, ForumPreferences p) sync* {
    final scheme = theme.colorScheme;
    yield ListTile(
      title: const Text('账号邮箱'),
      subtitle: Text(
        emails == null
            ? '点按查看本人邮箱'
            : ([
                emails!['email'],
                ...?emails!['secondary_emails'] as List?,
              ].whereType<String>().join('、')),
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      trailing: Icon(
        emails == null ? Icons.visibility_outlined : Icons.refresh_rounded,
        size: 18,
        color: scheme.onSurfaceVariant,
      ),
      onTap: () => _run(() async {
        emails = await api.revealEmails();
      }),
    );
    if (p.user['can_edit_email'] == true) {
      yield ListTile(
        title: const Text('更改主邮箱'),
        subtitle: Text(
          '填写新地址后，按水源官方邮件完成验证。',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: scheme.onSurfaceVariant,
        ),
        onTap: () => _email(false),
      );
    }
    if (p.user['can_edit_email'] == true &&
        (p.settings['max_allowed_secondary_emails'] as int? ?? 0) > 0) {
      yield ListTile(
        title: const Text('添加备用邮箱'),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: scheme.onSurfaceVariant,
        ),
        onTap: () => _email(true),
      );
    }
    if (emails != null) {
      for (final account
          in (emails!['associated_accounts'] as List? ?? []).whereType<Map>()) {
        yield ListTile(
          title: Text(account['name'] ?? '已绑定账号'),
          subtitle: Text(
            account['description'] ?? '已绑定',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
        );
      }
    }
  }

  Widget _accountExportTile(ThemeData theme) {
    final scheme = theme.colorScheme;
    return ListTile(
      title: const Text('导出账号数据'),
      subtitle: Text(
        '向水源申请个人数据归档',
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: scheme.onSurfaceVariant,
      ),
      onTap: () async {
        if (await _confirm('向水源申请个人数据归档？', '申请') && mounted) {
          await _run(() async {
            await api.exportArchive();
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('申请已提交，请留意站内通知。')));
            }
          });
        }
      },
    );
  }

  Future<void> _email(bool add) async {
    final address = await _text(
      add ? '添加备用邮箱' : '更改主邮箱',
      '',
      hint: '水源会发送验证邮件',
    );
    if (address == null || address.isEmpty || !mounted) return;
    await _run(() async {
      await api.requestEmail(address, add: add);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('已提交，请按水源官方提示完成验证。')));
      }
      emails = await api.revealEmails();
    });
  }

  Future<Map<String, dynamic>?> _pickImage(String type) async {
    final picked = await FilePicker.platform.pickFiles(type: FileType.image);
    final path = picked?.files.firstOrNull?.path;
    if (path == null || !mounted) return null;
    return api.uploadImage(path, type);
  }

  Widget _backgroundPreview(String url) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Align(
      alignment: Alignment.centerLeft,
      child: CachedImage(
        url: UrlHelper.resolveUrlWithCdn(url),
        height: 96,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => const Text('预览加载失败'),
      ),
    ),
  );

  Iterable<Widget> _profileActions(ThemeData theme, ForumPreferences p) sync* {
    final scheme = theme.colorScheme;
    if (p.settings['allow_profile_backgrounds'] == true) {
      for (final (perm, key, label) in [
        ('can_upload_profile_header', 'profile_background', '个人资料标题'),
        ('can_upload_user_card_background', 'card_background', '用户卡片背景'),
      ]) {
        if (p.user[perm] == true) {
          final field = '${key}_upload_url';
          final url = p.user[field] as String?;
          Widget? preview;
          if (url != null && url.isNotEmpty) {
            preview = _backgroundPreview(url);
          } else if (key == 'card_background' && !p.user.containsKey(field)) {
            // 完整资料可能省略卡片背景，打开此分区时再读取用户卡片。
            preview = FutureBuilder<String?>(
              future: _cardBackground ??= api.service
                  .getUserCard(api.username)
                  .then((card) => card.cardBackgroundUploadUrl),
              builder: (_, snapshot) {
                final image = snapshot.data;
                if (snapshot.hasError) return const Text('预览加载失败');
                return image == null || image.isEmpty
                    ? const SizedBox.shrink()
                    : _backgroundPreview(image);
              },
            );
          }
          yield ListTile(
            title: Text(label),
            subtitle: preview,
            trailing: Icon(
              Icons.chevron_right_rounded,
              color: scheme.onSurfaceVariant,
            ),
            onTap: () async {
              final mode = await _choose(label, {
                'upload': '选择图片',
                'clear': '移除背景',
              }, null);
              if (mode == null || !mounted) return;
              await _run(() async {
                String url = '';
                if (mode == 'upload') {
                  final img = await _pickImage(key);
                  if (img == null) return;
                  url = img['url'] as String;
                }
                await api.background('${key}_upload_url', url);
                await _load();
              });
            },
          );
        }
      }
    }
    if (p.settings['allow_featured_topic_on_user_profiles'] == true) {
      yield ListTile(
        title: const Text('精选话题'),
        subtitle: Text(
          p.user['featured_topic']?['title'] ?? '未设置',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        trailing: Icon(
          Icons.edit_outlined,
          size: 18,
          color: scheme.onSurfaceVariant,
        ),
        onTap: () async {
          final input = await _text(
            '精选话题编号',
            p.user['featured_topic']?['id']?.toString() ?? '',
            hint: '填写自己的话题编号，留空可移除',
          );
          if (input == null || !mounted) return;
          await _run(() async {
            final id = int.tryParse(input);
            if (input.isNotEmpty && (id == null || id <= 0)) {
              throw const FormatException('请填写正整数话题编号。');
            }
            await api.featureTopic(id);
            await _load();
          });
        },
      );
    }
  }

  Iterable<Widget> _ignored(ThemeData theme, ForumPreferences p) sync* {
    final scheme = theme.colorScheme;
    yield ListTile(
      title: const Text('忽略用户'),
      subtitle: Text(
        ((p.user['ignored_usernames'] as List?) ?? []).isEmpty
            ? '暂无忽略的用户'
            : ((p.user['ignored_usernames'] as List?) ?? []).join('、'),
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      trailing: Icon(Icons.person_add_alt_1_rounded, color: scheme.primary),
      onTap: () async {
        final name = await _text('忽略用户', '', hint: '填写水源用户名');
        if (name == null || name.isEmpty || !mounted) return;
        final days = await _choose('忽略多长时间？', {
          1: '一天',
          7: '一周',
          30: '一个月',
        }, null);
        if (days == null || !mounted) return;
        await _run(() async {
          await api.ignore(name, days as int);
          await _load();
        });
      },
    );
    for (final name
        in (p.user['ignored_usernames'] as List? ?? []).whereType<String>()) {
      yield ListTile(
        title: Text('@$name'),
        trailing: TextButton(
          onPressed: () async {
            if (await _confirm('不再忽略 @$name？', '确认') && mounted) {
              await _run(() async {
                await api.ignore(name, null);
                await _load();
              });
            }
          },
          child: const Text('取消忽略'),
        ),
      );
    }
  }

  Iterable<Widget> _securityDevices(ThemeData theme, ForumPreferences p) sync* {
    final scheme = theme.colorScheme;
    final tokens = p.rows('user_auth_tokens').toList();
    if (tokens.isEmpty) {
      yield ListTile(
        subtitle: Text(
          '暂无登录设备记录',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
      return;
    }
    for (final token in tokens) {
      final active = token['is_active'] == true;
      yield ListTile(
        title: Text('${token['device'] ?? '设备'} · ${token['browser'] ?? ''}'),
        subtitle: Text(
          active
              ? '当前会话'
              : TimeUtils.formatDetailTime(
                  TimeUtils.parseUtcTime(token['seen_at'] as String?),
                ),
          style: TextStyle(
            color: active ? scheme.primary : scheme.onSurfaceVariant,
          ),
        ),
        trailing: active || token['id'] is! int
            ? null
            : TextButton(
                style: TextButton.styleFrom(foregroundColor: scheme.error),
                child: const Text('退出设备'),
                onPressed: () async {
                  if (await _confirm(
                        '退出这个设备的登录会话？',
                        '退出设备',
                        destructive: true,
                      ) &&
                      mounted) {
                    await _run(() async {
                      await api.revokeSession(token['id']);
                      await _load();
                    });
                  }
                },
              ),
      );
    }
  }

  Iterable<Widget> _securityApps(ThemeData theme, ForumPreferences p) sync* {
    final scheme = theme.colorScheme;
    final apps = p.rows('user_api_keys').toList();
    if (apps.isEmpty) {
      yield ListTile(
        subtitle: Text(
          '没有已授权的应用',
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
      );
      return;
    }
    for (final app in apps) {
      yield ListTile(
        title: Text(app['application_name'] ?? '应用'),
        subtitle: Text(
          (app['scopes'] as List? ?? []).join('、'),
          style: TextStyle(color: scheme.onSurfaceVariant),
        ),
        trailing: TextButton(
          style: TextButton.styleFrom(foregroundColor: scheme.error),
          child: const Text('撤销授权'),
          onPressed: () async {
            if (await _confirm('撤销此应用对水源账号的访问权限？', '撤销', destructive: true) &&
                mounted) {
              await _run(() async {
                await api.revokeApp(app['id']);
                await _load();
              });
            }
          },
        ),
      );
    }
  }

  Iterable<Widget> _schedule(ThemeData theme, ForumPreferences p) sync* {
    final scheme = theme.colorScheme;
    final values =
        schedule ??
        p.user['user_notification_schedule'] as Map<String, dynamic>;
    void change(String key, Object v) =>
        setState(() => schedule = {...values, key: v});
    yield SwitchListTile(
      title: const Text('通知时段'),
      subtitle: Text(
        '仅在指定时段接收通知，使用账号时区。',
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
      value: values['enabled'] == true,
      onChanged: (v) => change('enabled', v),
    );
    String time(int m) => m < 0
        ? '全天静音'
        : '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}';
    if (values['enabled'] == true) {
      for (var i = 0; i < 7; i++) {
        final a = 'day_${i}_start_time',
            b = 'day_${i}_end_time',
            start = values[a] as int,
            end = values[b] as int;
        yield ListTile(
          title: Text('星期${'一二三四五六日'[i]}'),
          subtitle: Text(
            start < 0 ? '全天静音' : '${time(start)} – ${time(end)}',
            style: TextStyle(color: scheme.onSurfaceVariant),
          ),
          trailing: Icon(
            Icons.chevron_right_rounded,
            color: scheme.onSurfaceVariant,
          ),
          onTap: () async {
            final from = await _choose('开始时间', {
              -1: '全天静音',
              for (var n = 0; n < 1440; n += 30) n: time(n),
            }, start);
            if (from == null || !mounted) return;
            if (from == -1) {
              change(a, -1);
              return;
            }
            final to = await _choose('结束时间', {
              for (var n = (from as int) + 30; n <= 1440; n += 30) n: time(n),
            }, end);
            if (to != null && mounted) {
              setState(() => schedule = {...values, a: from, b: to});
            }
          },
        );
      }
    }
  }

  Iterable<Widget> _calendar(ThemeData theme) sync* {
    final scheme = theme.colorScheme;
    yield ListTile(
      title: const Text('订阅状态'),
      subtitle: Text(
        subscribed == true
            ? '已启用。重新生成链接会让旧链接失效。'
            : '生成私人链接，可在日历应用订阅书签提醒。请勿分享链接。',
        style: TextStyle(color: scheme.onSurfaceVariant),
      ),
    );
    if (subscribed == null) return;
    yield ListTile(
      title: Text(subscribed == true ? '重新生成订阅链接' : '生成订阅链接'),
      trailing: Icon(
        Icons.chevron_right_rounded,
        color: scheme.onSurfaceVariant,
      ),
      onTap: () async {
        if (subscribed == true &&
            !await _confirm('使旧订阅链接失效并生成新链接？', '重新生成', destructive: true)) {
          return;
        }
        if (!mounted) return;
        await _run(() async {
          feeds =
              (await api.calendar(method: 'POST'))['urls']
                  as Map<String, dynamic>;
          subscribed = true;
        });
      },
    );
    for (final entry in (feeds ?? {}).entries) {
      yield ListTile(
        title: Text(entry.key == 'bookmarks' ? '书签提醒' : entry.key),
        trailing: TextButton(
          child: const Text('复制私人链接'),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: entry.value as String));
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('已复制，请勿分享。')));
            }
          },
        ),
      );
    }
    if (subscribed == true) {
      yield ListTile(
        title: Text('撤销订阅', style: TextStyle(color: scheme.error)),
        onTap: () async {
          if (await _confirm('所有订阅链接将失效，继续吗？', '撤销', destructive: true) &&
              mounted) {
            await _run(() async {
              await api.calendar(method: 'DELETE');
              subscribed = false;
              feeds = null;
            });
          }
        },
      );
    }
  }
}
