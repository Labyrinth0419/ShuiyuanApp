// 水源助手 · 原生客户端适配。功能名称沿用水源助手 1.10.1。
Shuiyuan.register({
  apiVersion: 1,
  id: 'shuiyuan-helper',
  name: '水源助手',
  version: '0.3.0',
  features: [
    {
      id: 'view-post-raw', title: '查看帖子源代码', group: '帖子',
      hook: 'postMenuAction', enabledByDefault: true,
      render() { return 'viewRaw'; }
    },
    {
      id: 'show-liked-usernames', title: '显示点赞人用户名', group: '点赞',
      hook: 'likedUserLabel', enabledByDefault: true,
      render({username}) { return username; }
    },
    {
      id: 'show-retort-users', title: '显示贴表情人用户名', group: 'Emoji 表情',
      hook: 'retortUsersLabel', enabledByDefault: true,
      options: [
        {id: 'separator', title: '用户名分隔符', defaultValue: '；'},
        {id: 'show-expand-collapse-button', title: '显示展开/收起按钮', defaultValue: true},
        {id: 'expand-by-default', title: '默认展开名单', defaultValue: true}
      ],
      render({usernames}, options) {
        return {usernames, separator: options.separator, collapsible: options['show-expand-collapse-button'], expanded: options['expand-by-default']};
      }
    },
    {
      id: 'expand-who-liked', title: '自动展开点赞人列表', group: '点赞',
      hook: 'autoExpandLikes', enabledByDefault: true,
      options: [{id: 'expand-interval-ms', title: '展开间隔（毫秒）', defaultValue: 100}],
      render({likeCount}, options) { return likeCount > 0 ? options['expand-interval-ms'] : null; }
    },
    {
      id: 'parse-duration-in-user-violation-announcements', title: '标注小黑屋处罚天数', group: '公示',
      hook: 'topicPostNote', topicId: 2105, enabledByDefault: false,
      render({paragraphs, createdAtMs}) {
        for (const p of paragraphs) {
          const match = p.match(/(?:^|\n)\s*时长[：:]\s*[^\n]*?(\d{4})\s*年\s*(\d{1,2})\s*月\s*(\d{1,2})\s*[日号]/u);
          if (!match) continue;
          const [y, m, d] = match.slice(1).map(Number);
          const end = new Date(Date.UTC(y, m - 1, d));
          if (end.getUTCFullYear() !== y || end.getUTCMonth() !== m - 1 || end.getUTCDate() !== d) continue;
          // 以北京时间的日历日期计算，而不是以设备时区或经过的小时数计算。
          const day = 86400000;
          const days = end.getTime() / day - Math.floor((createdAtMs + 8 * 3600000) / day);
          if (days >= 0) return `处罚时长：${days} 天`;
        }
        return null;
      }
    }
  ]
});
