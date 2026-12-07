/// 水源账号偏好，仅列出 Discourse 用户接口允许编辑的字段。
enum ForumPrefSection {
  account('账号', 'account'),
  security('安全', 'security'),
  profile('个人资料', 'profile'),
  emails('邮件', 'emails'),
  notifications('通知', 'notifications'),
  tracking('跟踪', 'tracking'),
  users('用户', 'users'),
  interface('界面', 'interface'),
  navigation('导航菜单', 'navigation-menu'),
  calendar('日历订阅', 'calendar-subscriptions'),
  chat('聊天', 'chat'),
  rewind('年度回顾', 'rewind');

  const ForumPrefSection(this.title, this.slug);
  final String title, slug;
}

enum PrefEditor { toggle, choice, text, multiline, names, categories }

class ForumPrefField {
  const ForumPrefField(
    this.key,
    this.label,
    this.editor, [
    this.choices = const {},
  ]);
  final String key, label;
  final PrefEditor editor;
  final Map<Object, String> choices;
}

class ForumPreferences {
  ForumPreferences(this.user, this.settings, this.site);
  final Map<String, dynamic> user, settings, site;
  Map<String, dynamic> get options =>
      user['user_option'] as Map<String, dynamic>;
  Object? value(String key) {
    if (key.startsWith('user_field:')) {
      return user['user_fields']?[key.substring(11)];
    }
    final raw = options.containsKey(key) ? options[key] : user[key];
    // 时区属于账号偏好，顶层的公开时区可能已经过隐私处理。
    if (raw is List && (key.endsWith('_tags') || key.endsWith('_usernames'))) {
      return raw
          .map((v) => v is Map ? v['name'] : v)
          .whereType<String>()
          .join(',');
    }
    return raw;
  }

  Iterable<ForumPrefSection> get sections => ForumPrefSection.values.where(
    (s) => switch (s) {
      ForumPrefSection.chat =>
        settings['chat_enabled'] == true &&
            (user['can_chat'] == true || user['admin'] == true),
      ForumPrefSection.tracking =>
        user['can_change_tracking_preferences'] == true,
      ForumPrefSection.rewind =>
        settings['discourse_rewind_enabled'] == true &&
            options.containsKey('discourse_rewind_enabled'),
      _ => true,
    },
  );

  Iterable<Map> rows(String key) =>
      (user[key] as List? ?? const []).whereType<Map>();
  Map<Object, String> get categoryNames => {
    for (final c in (site['categories'] as List? ?? []).whereType<Map>())
      if (c['id'] is int) c['id']: c['name'].toString(),
  };

  Iterable<ForumPrefField> fields(ForumPrefSection section) sync* {
    if (!sections.contains(section)) return;
    const toggle = PrefEditor.toggle,
        choice = PrefEditor.choice,
        text = PrefEditor.text,
        names = PrefEditor.names;
    const mail = {0: '总是', 1: '仅在离开时', 2: '从不'};
    final groups = rows('groups');
    final fields = switch (section) {
      ForumPrefSection.account => [
        if (settings['enable_names'] == true && user['can_edit_name'] == true)
          const ForumPrefField('name', '显示名称', text),
        if (groups.any((g) => g['title'] is String) ||
            rows('badges').any((b) => b['allow_title'] == true) ||
            user['title'] != null)
          ForumPrefField('title', '头衔', choice, {
            '': '无',
            for (final g in groups)
              if (g['title'] is String && g['title'] != '')
                g['title']: g['title'],
            for (final b in rows('badges'))
              if (b['allow_title'] == true) b['name']: b['name'],
          }),
        if (settings['user_selected_primary_groups'] == true &&
            groups.isNotEmpty)
          ForumPrefField('primary_group_id', '主要群组', choice, {
            '': '无',
            for (final g in groups)
              if (g['automatic'] == false || g['id'] == 2) g['id']: g['name'],
          }),
        if (groups.any((g) => g['flair_url'] != null))
          ForumPrefField('flair_group_id', '头像徽标', choice, {
            '': '无',
            for (final g in groups)
              if (g['flair_url'] != null) g['id']: g['name'],
          }),
      ],
      ForumPrefSection.profile => [
        if (user['can_change_bio'] == true)
          const ForumPrefField('bio_raw', '个人简介', PrefEditor.multiline),
        if (user['can_change_location'] == true)
          const ForumPrefField('location', '所在地', text),
        if (user['can_change_website'] == true)
          const ForumPrefField('website', '个人网站', text),
        const ForumPrefField('timezone', '时区（如 Asia/Shanghai）', text),
        if (settings['allow_users_to_hide_profile'] == true)
          const ForumPrefField('hide_profile', '隐藏公开个人资料', toggle),
        if (options['default_calendar'] != 'none_selected')
          const ForumPrefField('default_calendar', '默认日历', choice, {
            'google': 'Google',
            'outlook': 'Outlook',
            'apple': 'Apple',
            'ics': 'ICS 文件',
          }),
        for (final f in (site['user_fields'] as List? ?? []).whereType<Map>())
          if (f['editable'] == true &&
              ['text', 'dropdown', 'confirm'].contains(f['field_type']))
            ForumPrefField(
              'user_field:${f['id']}',
              f['name'].toString(),
              f['field_type'] == 'dropdown'
                  ? choice
                  : f['field_type'] == 'confirm'
                  ? choice
                  : text,
              f['field_type'] == 'confirm'
                  ? {'true': '是', 'false': '否'}
                  : {
                      for (final v in f['options'] as List? ?? [])
                        v.toString(): v.toString(),
                    },
            ),
      ],
      ForumPrefSection.emails => [
        if (settings['chat_enabled'] == true && options['chat_enabled'] == true)
          const ForumPrefField('chat_email_frequency', '聊天邮件', choice, {
            'never': '从不',
            'when_away': '离开时',
          }),
        const ForumPrefField('email_level', '提及、回复和关注话题的邮件', choice, mail),
        const ForumPrefField('email_messages_level', '私信邮件', choice, mail),
        const ForumPrefField('email_previous_replies', '邮件内附带之前的回复', choice, {
          0: '总是',
          1: '未发过邮件时',
          2: '从不',
        }),
        const ForumPrefField('email_in_reply_to', '邮件中引用被回复的内容', toggle),
        if (settings['disable_digest_emails'] != true) ...[
          const ForumPrefField('email_digests', '接收活动摘要', toggle),
          const ForumPrefField('digest_after_minutes', '摘要频率', choice, {
            30: '每半小时',
            60: '每小时',
            1440: '每天',
            10080: '每周',
            43200: '每月',
            259200: '每半年',
          }),
          const ForumPrefField('include_tl0_in_digests', '摘要中包含新用户内容', toggle),
        ],
        if (settings['disable_mailing_list_mode'] != true) ...[
          const ForumPrefField('mailing_list_mode', '邮件列表模式', toggle),
          const ForumPrefField(
            'mailing_list_mode_frequency',
            '邮件列表频率',
            choice,
            {1: '每篇帖子', 2: '除自己的帖子外逐篇发送'},
          ),
        ],
      ],
      ForumPrefSection.notifications => [
        const ForumPrefField('like_notification_frequency', '点赞通知', choice, {
          0: '每次',
          1: '首次及每日汇总',
          2: '仅首次',
          3: '从不',
        }),
        if (settings['chat_enabled'] == true &&
            options['chat_enabled'] == true) ...[
          const ForumPrefField(
            'ignore_channel_wide_mention',
            '忽略频道全体提及',
            toggle,
          ),
          const ForumPrefField(
            'chat_header_indicator_preference',
            '聊天未读标记',
            choice,
            {
              'never': '从不',
              'all_new': '所有新消息',
              'dm_and_mentions': '私聊和提及',
              'only_mentions': '仅提及',
            },
          ),
        ],
        const ForumPrefField('notify_on_linked_posts', '帖子被链接时通知', toggle),
        if (user['admin'] == true)
          const ForumPrefField(
            'enable_upcoming_change_available_notifications',
            '接收即将上线的变更通知',
            toggle,
          ),
      ],
      ForumPrefSection.tracking => [
        const ForumPrefField(
          'new_topic_duration_minutes',
          '哪些话题算作新话题',
          choice,
          {
            -1: '未读过',
            1440: '最近一天',
            2880: '最近两天',
            10080: '最近一周',
            20160: '最近两周',
            -2: '上次访问后',
          },
        ),
        const ForumPrefField(
          'auto_track_topics_after_msecs',
          '阅读多久后自动跟踪',
          choice,
          {
            -1: '从不',
            0: '立即',
            30000: '30 秒',
            60000: '1 分钟',
            120000: '2 分钟',
            180000: '3 分钟',
            240000: '4 分钟',
            300000: '5 分钟',
            600000: '10 分钟',
          },
        ),
        const ForumPrefField(
          'notification_level_when_replying',
          '回复后的通知级别',
          choice,
          {1: '不变', 2: '跟踪', 3: '关注'},
        ),
        for (final (prefix, label) in [
          ('watched', '关注'),
          ('tracked', '跟踪'),
          ('watched_first_post', '关注首帖'),
          if (settings['mute_all_categories_by_default'] == true)
            ('regular', '常规')
          else
            ('muted', '静音'),
        ])
          ForumPrefField(
            '${prefix}_category_ids',
            '$label分区',
            PrefEditor.categories,
            categoryNames,
          ),
        if (settings['tagging_enabled'] == true)
          for (final (k, l) in [
            ('watched_tags', '关注标签'),
            ('tracked_tags', '跟踪标签'),
            ('watching_first_post_tags', '关注首帖标签'),
            ('muted_tags', '静音标签'),
          ])
            ForumPrefField(k, l, names),
        const ForumPrefField(
          'watched_precedence_over_muted',
          '关注优先于静音',
          toggle,
        ),
      ],
      ForumPrefSection.users => [
        if (user['can_mute_users'] == true)
          const ForumPrefField('muted_usernames', '静音用户', names),
        if (user['can_send_private_messages'] == true) ...[
          const ForumPrefField('allow_private_messages', '允许接收私信', toggle),
          const ForumPrefField('enable_allowed_pm_users', '限制可发私信的用户', toggle),
          const ForumPrefField('allowed_pm_usernames', '允许私信的用户', names),
        ],
      ],
      ForumPrefSection.interface => [
        const ForumPrefField(
          'bookmark_auto_delete_preference',
          '书签自动清理',
          choice,
          {0: '保留书签和提醒', 3: '只清除提醒', 1: '提醒后删除书签', 2: '回复后删除书签'},
        ),
        const ForumPrefField('text_size', '网页字号', choice, {
          'smallest': '最小',
          'smaller': '小',
          'normal': '标准',
          'larger': '大',
          'largest': '最大',
        }),
        const ForumPrefField('interface_color_mode', '网页配色', choice, {
          1: '自动',
          2: '浅色',
          3: '深色',
        }),
        if (settings['allowed_user_locales'] != null &&
            (settings['available_locales'] is List))
          ForumPrefField('locale', '论坛界面语言', choice, {
            '': '站点默认',
            for (final l
                in (settings['available_locales'] as List).whereType<Map>())
              if (l['value'] is String)
                l['value']: (l['nativeName'] ?? l['name'] ?? l['value'])
                    .toString(),
          }),
        const ForumPrefField('homepage_id', '网页默认首页', choice, {
          1: '最新',
          2: '分区',
          3: '未读',
          4: '新话题',
          5: '热门',
          6: '书签',
          7: '未浏览',
          8: '热议',
        }),
        const ForumPrefField('external_links_in_new_tab', '新标签页打开外部链接', toggle),
        const ForumPrefField('enable_quoting', '选中文字时显示引用按钮', toggle),
        const ForumPrefField('enable_smart_lists', '智能列表', toggle),
        if (settings['automatically_unpin_topics'] == true)
          const ForumPrefField(
            'automatically_unpin_topics',
            '读完后自动取消置顶',
            toggle,
          ),
        const ForumPrefField('dynamic_favicon', '动态网站图标', toggle),
        const ForumPrefField(
          'enable_markdown_monospace_font',
          '源码编辑器使用等宽字体',
          toggle,
        ),
        const ForumPrefField('title_count_mode', '页面标题计数', choice, {
          'notifications': '通知',
          'contextual': '按页面内容',
        }),
        const ForumPrefField('send_shortcut', '发送快捷键', choice, {
          'enter': 'Enter',
          'meta_enter': 'Ctrl / ⌘ + Enter',
        }),
        const ForumPrefField('skip_new_user_tips', '跳过新用户提示', toggle),
        if (settings['presence_enabled'] == true)
          const ForumPrefField('hide_presence', '对其他用户隐藏在线状态', toggle),
      ],
      ForumPrefSection.navigation => [
        const ForumPrefField(
          'sidebar_link_to_filtered_list',
          '侧边栏优先打开新话题或未读列表',
          toggle,
        ),
        const ForumPrefField(
          'sidebar_show_count_of_new_items',
          '显示新话题和未读数量',
          toggle,
        ),
      ],
      ForumPrefSection.chat => [
        const ForumPrefField('chat_enabled', '启用聊天', toggle),
        const ForumPrefField(
          'chat_announce_new_messages',
          '用屏幕阅读器播报新消息',
          toggle,
        ),
        const ForumPrefField('chat_new_message_sound', '新消息提示音', toggle),
        const ForumPrefField('chat_separate_sidebar_mode', '独立聊天侧边栏', choice, {
          'always': '总是',
          'fullscreen': '仅全屏',
          'never': '从不',
        }),
        if (settings['enable_emoji'] == true) ...[
          const ForumPrefField('chat_quick_reaction_type', '快捷回应', choice, {
            'frequent': '常用',
            'custom': '自定义',
          }),
          const ForumPrefField(
            'chat_quick_reactions_custom',
            '自定义回应（用 | 分隔三个表情名）',
            text,
          ),
        ],
      ],
      ForumPrefSection.rewind => [
        const ForumPrefField('discourse_rewind_enabled', '启用年度回顾', toggle),
        const ForumPrefField(
          'discourse_rewind_share_publicly',
          '公开分享年度回顾',
          toggle,
        ),
      ],
      _ => <ForumPrefField>[],
    };
    for (final f in fields) {
      if (user.containsKey(f.key) ||
          options.containsKey(f.key) ||
          f.key.startsWith('user_field:') ||
          const {
            'bio_raw',
            'location',
            'website',
            'name',
            'primary_group_id',
            'flair_group_id',
            'title',
          }.contains(f.key)) {
        yield f;
      }
    }
  }

  /// 仅序列化本分区中当前账号可编辑、且用户实际改过的字段。
  Map<String, dynamic> changes(
    ForumPrefSection section,
    Map<String, dynamic> edits,
  ) {
    final result = <String, dynamic>{};
    for (final f in fields(section)) {
      if (!edits.containsKey(f.key)) continue;
      final v = edits[f.key];
      if (f.key.startsWith('user_field:')) {
        (result.putIfAbsent('user_fields', () => <String, dynamic>{}) as Map)[f
                .key
                .substring(11)] =
            v;
      } else if (f.editor == PrefEditor.categories) {
        result[f.key] = (v as List).isEmpty ? [-1] : v;
      } else if (f.editor == PrefEditor.names) {
        result[f.key] = v
            .toString()
            .split(RegExp('[,，\\n]'))
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toSet()
            .join(',');
      } else {
        result[f.key] = v;
      }
    }
    return result;
  }
}
