# 本地 JS 插件 API v1

在「设置 → 本地插件」导入 UTF-8 `.js` 文件，或安装随包的[水源助手示例](../assets/plugins/shuiyuan-helper.js)。这是给原生界面的新接口，不执行油猴脚本，也不需要 WebView。应用保存脚本快照，删除原文件不影响使用。重新导入相同 ID 的文件并确认替换，即可保留已有设置和启停状态。已安装旧版水源助手时，点「重新导入水源助手示例」更新。

## 写一个插件

```js
Shuiyuan.register({
  apiVersion: 1, id: 'short-names', name: '简短用户名', version: '1.0',
  features: [{
    id: 'short', title: '缩写点赞人用户名', group: '点赞',
    hook: 'likedUserLabel', enabledByDefault: true,
    options: [{id: 'length', title: '最多显示字符数', defaultValue: 12}],
    render({username}, {length}) {
      const limit = Math.max(1, length);
      return username.length > limit ? username.slice(0, limit) + '…' : username;
    }
  }]
});
```

每个文件注册一个插件。插件 ID 在设备上唯一；功能 ID 在插件内唯一，选项 ID 在功能内唯一。ID 以小写字母开头，允许小写字母、数字、`_`、`-`、`.`，最长 64 个字符。`enabled` 是保留的选项名。设置页根据功能分组及 `defaultValue` 生成开关、整数和文本输入框；配置仅保存在本机，可复制为 JSON、粘贴导入或恢复默认。

| hook | 每次 render 的输入 | 展示位置 |
| --- | --- | --- |
| `likedUserLabel` | `{username: string}` | 已展开的点赞列表，24px 头像旁 |
| `retortUsersLabel` | `{emoji: string, usernames: string[]}` | 对应贴表情胶囊旁，不改变胶囊点击行为 |
| `postMenuAction` | `{postId: int, topicId: int, postNumber: int}` | 楼层「⋯」菜单；返回 `"viewRaw"` 添加「查看帖子源代码」，返回 `null` 或空字符串则不显示 |
| `profileMenuAction` | `{}` | 当前账号资料页；返回 `"receivedRetortStats"` 显示「统计被贴表情」，空值不显示 |
| `autoExpandLikes` | `{likeCount: int}` | 返回毫秒间隔，仅已登录、可见且有赞的楼层排队展开 |
| `topicPostNote` | `{paragraphs: string[], createdAtMs: int}` | 在功能声明中指定一个正整数 `topicId`，只对该话题可见楼层追加纯文字注记，不读取私信、隐藏或已删除楼层 |

`render(row, options)` 为同步函数；返回 `null` 或空字符串表示不处理。旧的纯文字标签仍可用。`retortUsersLabel` 也可返回 `{usernames, separator, collapsible, expanded}`：名单必须来自该行提供的用户名，分隔符默认 `；`，`collapsible` 默认 `false`，`expanded` 默认 `true`。宿主负责逐个名字打开用户卡，不执行插件提供的点击代码。可折叠名单共用楼层开关，首个可折叠名单决定初始状态。

`autoExpandLikes` 返回整数，宿主限制在 100–60000 ms。多个规则采用第一个有效间隔；排队离屏即取消，实际请求复用原生分页列表。当前页面内的手动展开/收起优先于插件。`topicPostNote` 收到的是顶层段落文本（排除引用、代码，保留换行）及发帖时刻的 Unix 毫秒值。水源助手的处罚天数仅在 2105 号话题按北京时间日历日期计算，默认不启用。

## 查看帖子原文

水源助手 **0.3.0** 新增「帖子 → 查看帖子源代码」，默认开启。已安装旧版时需重新导入示例并确认替换，原有功能配置和插件启停状态会保留。使用入口是楼层「⋯ → 查看帖子源代码」。

```js
{
  id: 'view-post-raw', title: '查看帖子源代码', group: '帖子',
  hook: 'postMenuAction', enabledByDefault: true,
  render({postNumber}) { return postNumber > 0 ? 'viewRaw' : null; }
}
```

`postMenuAction` 只在打开菜单后运行，目前仅允许 `viewRaw`。脚本不能指定 URL、替换目标帖子编号或注册点击回调；同一操作只显示一个入口。停用功能或整个插件后，已打开菜单中的入口也会移除；脚本失败不影响原菜单。已删除或隐藏的楼层不提供该入口。

点击后由 App 使用当前账号向 `/posts/{postId}.json` 请求 `raw`，是否可读由服务端决定，不要求拥有编辑权限。独立面板以可选择的纯文本展示并支持复制全部，保留原始空白，不执行 HTML、不用 `cooked` 替代、不把原文交给 JS，也不持久保存。未点击时不会预取原文；读取失败显示提示，可手动重试。

## 手动统计被贴表情

可在「本地插件」独立安装[被贴表情统计](../assets/plugins/received-retort-stats.js)。在自己的资料页点统计按钮才开始读取：每批最多 30 条发言，可按需继续；结果只留在当前面板。按楼层和表情累计其他用户的 Retort 次数，不把点赞或单层是否有表情混进统计。

接口和计数口径参考水源 [110 楼的脚本](https://shuiyuan.sjtu.edu.cn/t/202121/110)及[132 楼的修正](https://shuiyuan.sjtu.edu.cn/t/202121/132)，不执行原脚本。脚本只返回固定菜单操作，收不到发言、账号凭据或网络结果。

## 发帖签名档

可独立安装[发帖签名档](../assets/plugins/shuiyuan-post-signature.js)，仅从此插件卡片进入原生富文本编辑页，为当前账号填写并开启，保存为 Markdown。参考[水源网页签名脚本](https://shuiyuan.sjtu.edu.cn/t/232413/1)：发送公开新话题或回复时，App 把签名以分隔线附在 Markdown 正文后。关闭插件立即停止追加，不影响已发内容、旧帖编辑、私信或草稿。不将签名或正文交给 JS。

## 执行边界

- 每批最多 64 条，在后台 isolate 内的独立 QuickJS 上下文中调用；不要用全局变量保存跨批状态。当前不支持异步回调、网络、文件、网页 DOM、Cookie 或 Dart 服务对象。
- 文件上限 128 KiB，每个上下文的 JS 堆上限 8 MiB、栈 256 KiB、每次同步执行预算 100 ms。宿主只接受对应接口允许的文字、名单、间隔或预定义菜单操作；不把返回值作为 HTML 或代码执行。脚本失败时保留原生页面和按钮。资源限制不是操作系统级安全沙箱，仍应只安装可信来源的脚本。
- 未提供适用于浏览器的脚本执行后备方案。Windows 发布包须随附 `jsf.dll`；其他原生平台由 `jsf` 插件构建对应库。

## 验证

`flutter test --no-pub test/plugins/`。宿主单测若未打包本机动态库，可将 `JSF_LIBRARY_PATH` 指向 `jsf.dll` 或已编译的 `libjsf.so`。真机验收：展开点赞列表，查看同帖不同表情的名单，修改分隔符，然后分别关闭单项和整个插件；确认展示随之更新且原按钮行为不变。
