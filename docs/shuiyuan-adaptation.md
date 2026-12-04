# 水源站点适配

## 站点与身份

- 主站：`https://shuiyuan.sjtu.edu.cn`，集中定义于 `lib/config/site_config.dart`。
- 公开媒体：`shuiyuan.s3.jcloud.sjtu.edu.cn`；实际 CDN / S3 地址继续以 HTML 的 `data-discourse-setup` 为准。
- 显示名称：水源社区。
- Dart 包：`shuiyuanapp`。
- Android / Apple / Linux 标识：`com.github.labyrinth0419.shuiyuanapp`；测试 bundle 的后缀保留。
- 自定义深链：`shuiyuanapp://topic/{id}/{post}`、`shuiyuanapp://user/{username}`。
- Discourse 授权回调保留 `discourse://auth_redirect`，并沿用 nonce 校验。

应用品牌、包名和本地 Cookie 目录均与旧客户端分离。Linux.do 不再是论坛请求目标。上游名称仅用于致谢、内部渲染组件名称以及必要的旧数据安全过滤。

## 网络

论坛 API 和首页预加载走 Dio 的标准 HTTPS 通道，不启动本地代理、DoH、证书安装或 Cloudflare 验证。jAccount 仍使用站点官方登录页和系统 WebView；论坛会话、CSRF、限流及幂等重试不因直连而关闭。

## 隐私

客户端不集成 Firebase Analytics、Crashlytics 或 Sentry，不向第三方发送崩溃堆栈、ANR 或页面轨迹。登录后打开话题会向水源记录访问；只有在前台阅读可见楼层才向 `/topics/timings` 提交楼层号与停留毫秒数，用于网页和客户端续读。列表预览和后台预加载不算阅读。设置 → 功能设置 → 水源隐私可分别关闭链接点击统计、在线状态和正在输入提示，三项默认开启；关闭不影响阅读同步。输入提示不包含正文。聊天已读回执、论坛正常请求和用户主动操作不属于匿名访问，站方仍可能据此判断活动。登录二维码从相册或截图在本机解码。

## 登录

水源启用了 `login_required`，关闭了本地用户名密码登录，认证提供者为 `jaccount`。

客户端从水源的 `/auth/jaccount` 发起登录，由水源跳转到 jAccount 官方认证页；移动端的交我办快速登录按钮和本次唤起链接由认证页提供。不会抓取、保存或自动填充统一认证密码。只在回到水源 HTTPS 页面并识别到当前用户后同步 Discourse 的 `_t` / `_forum_session`；统一认证服务的 Cookie 不应写入论坛 CookieJar。

水源不依赖 Linux.do 的 `_rt` 指纹 Cookie，因此移除了相关指纹脚本发现、执行和等待。CSRF、会话代际校验和登出处理仍由原有通用网络链维护。

Android manifest 不声明未经站方部署的 `autoVerify`。HTTPS 链接能否自动唤起客户端，取决于设备选择以及服务端的关联文件，不能仅凭客户端配置保证。

## API 与插件差异

兼容水源的旧式 `data-preloaded="…"` 预加载格式和独立 S3 地址。可选功能应以站点设置、服务端能力字段为准；水源关闭 `discourse-reactions`，但启用了 Retort。楼层的爱心（含快捷键）走原生 `post_actions`，读取 `actions_summary` 中 `id=2` 的状态与权限。独立笑脸使用 Retort，点击已有表情可跟贴或在站点时限内撤回自己的表情；两者不共用计数。

删除了积分 / CDK / 打赏、Connect 统计和信任要求页面、Linux.do 专属的回复扣积分 / 分类字数 / 字数提示插件。用户资料中的统计继续使用标准 Summary API；旧统计配置中的未知数据源、无效项目会回退或过滤，不再访问 Connect。

水源没有 Boost 列表入口，动态追踪也不再请求该非标准接口；通用模型中的可选字段不作为站点支持该功能的证据。

## 上传

验证时水源的设置为图片 20MB、附件 200MB。运行时优先读取 `max_image_size_kb` / `max_attachment_size_kb`，默认值只用于预加载缺失的情况。

媒体上传遵循 `authorized_extensions`，管理员的额外白名单仅适用于管理员。MP3 / MP4 / FLAC 保持真实扩展名；同为 MP4 容器的 AAC `.m4a` 在白名单允许 MP4 时使用 `.mp4` 文件名与 `audio/mp4` MIME。其他不受支持的格式明确报错，不伪装成 `.xz`。

## 发布与图标

官方公开资源：

- 矢量小图标：`https://shuiyuan.s3.jcloud.sjtu.edu.cn/original/4X/b/6/3/b632fabd08c13646355a85233cdaea8d6faac55b.svg`
- 应用图标原图：`https://shuiyuan.s3.jcloud.sjtu.edu.cn/original/4X/3/6/7/367cb152ca2cc40f1cf3e7ede4ff8069727167cc.png`

`tool/generate_shuiyuan_icons.py` 从这些仓库内资源生成 Android、Apple、Windows、Web 和 Flatpak 图标，不需要登录 Cookie。

自动更新默认关闭。构建参数 `SHUIYUAN_UPDATE_REPOSITORY=owner/repository` 仅应指向本分支的发布仓库；不能继续使用 FluxDO 上游的 release 作为本分支的更新包。

## 验证边界

单元测试覆盖站点与域名边界、深链、剪贴板、扫码协议、旧式预加载、媒体限制、白名单和播放短链。可选的 `shuiyuan_readonly_smoke_test.dart` 通过进程环境变量接收 Cookie，只读验证会话、站点及话题列表，不打印用户内容或凭证。

自动测试不能替代真实设备上的交我办登录、发帖、上传、通知、应用签名与链接唤起验证。这些交互不得用测试脚本在真实账号下擅自执行。
