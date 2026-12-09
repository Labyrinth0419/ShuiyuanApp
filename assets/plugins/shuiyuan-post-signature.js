Shuiyuan.register({
  apiVersion: 1,
  id: 'shuiyuan-post-signature',
  name: '发帖签名档',
  version: '1.0.0',
  features: [{
    id: 'public-post-signature',
    title: '启用签名档功能',
    group: '发帖',
    hook: 'postSignature',
    enabledByDefault: true,
    render() { return null; }
  }]
});
