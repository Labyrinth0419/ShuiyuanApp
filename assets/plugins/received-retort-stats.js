Shuiyuan.register({
  apiVersion: 1,
  id: 'received-retort-stats',
  name: '被贴表情统计',
  version: '1.0.0',
  features: [{
    id: 'my-retort-stats',
    title: '在自己的资料页显示统计入口',
    group: '资料页',
    hook: 'profileMenuAction',
    enabledByDefault: true,
    render() { return 'receivedRetortStats'; }
  }]
});
