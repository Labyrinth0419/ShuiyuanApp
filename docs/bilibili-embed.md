# 帖内 B 站播放器：倍速与清晰度

Windows 试用版反馈是「点击倍速后暂停」和「不能切换清晰度」，不是缺少倍速按钮。两者不宜归为同一个登录问题。

| 实现 | 谁负责控件 | 对水源 App 的参考 |
| --- | --- | --- |
| [acm-21 的 Discourse Onebox 插件](https://github.com/acm-21/discourse-onebox-bilibili/blob/ffcc3f6fc1fc87e2e494754afddd294883aa6ad7/plugin.rb#L28-L39) | Onebox 输出 B 站官方 iframe，没实现倍速或选画质的逻辑。 | 同类论坛方案；不是水源已安装该插件的证据。 |
| [bilibili-embed-renderer](https://github.com/zeffon/bilibili-embed-renderer/blob/130854c60e64ce8cdf805e6f81cadb6256871228/packages/react/src/index.tsx#L47-L73) | 把 `highQuality` 布尔值拼成 `high_quality=1/0`，仍由 B 站显示控件。 | 它没有枚举可选清晰度，也没处理倍速。现行[外链播放器文档](https://player.bilibili.com/)没有列出 `high_quality`、指定分辨率或设置倍速的 URL 参数，不能据此保证功能。 |
| [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus/blob/217fb54f51f6764176319bbdedab2a7522d75401/lib/plugin/pl_player/controller.dart#L1197-L1205) | 倍速直接调用自己播放器的 `setRate`；[清晰度选择](https://github.com/bggRGjQaUbCoE/PiliPlus/blob/217fb54f51f6764176319bbdedab2a7522d75401/lib/pages/video/controller.dart#L975-L1001)使用返回的视频轨、`acceptQuality` 和 `supportFormats`。 | 属于自建播放体验，不是给 iframe 加两个参数。只能选择实际可用的媒体档位；[B 站画质公告](https://www.bilibili.com/blackboard/activity-quality2pc.html)区分了片源支持和部分档位的会员权益。 |

## 当前证据与下一步

- 原来的播放路径是点封面后用 WebView 替换，桌面交互遮罩仅在 macOS 开启。检查位置：`lib/widgets/content/discourse_html_content/builders/lazy_video_builder.dart` 和 `iframe_builder.dart`。这不等于已排除 Windows WebView2 的输入问题。
- 用未登录的 Edge 对比过从 App 导出的宿主页与仅移除 iframe sandbox 的对照。没有得到能在**持续播放时**点击真实倍速选项的稳定复现，不能证明暂停由登录、sandbox 或 B 站控件引起。
- 最有区分度的验证：同一台 Windows、同一视频、相同 B 站登录状态，在「App 帖内」「Edge 里的同一嵌入页」「B 站原页」分别点击 1.5×；记录菜单有没有展开、恢复播放后倍速是否生效、画质是否列出多个可选档位。只有 App 失败时先查 WebView2 点击命中与弹出菜单；两种嵌入都失败、原页正常时保留标题进原页，不因这条反馈接入 B 站账号或承诺高清。

## 原生播放评估

- 水源现有的 `VideoPlayerSession` 可以拿一条媒体地址，Android 走原生 `video_player`，Windows 走项目已有的 media_kit 后端；`MediaControlsOverlay` 已提供倍速。若能通过平台正常提供的方式获得单个可播源，显示和倍速可复用；B 站 DASH 的独立音视频轨及清晰度切换，则还需要单独验证双轨接入、换档和续播，不能直接把视频轨 URL 当完整视频播放。
- 用 Windows 本机 DNS 与 Google 公共 DoH 对照，`player.bilibili.com`、`www.bilibili.com` 和 `api.bilibili.com` 都返回 A 记录；不同解析器返回的 CDN 地址不同，不足以判定污染。同轮正常 HTTPS 请求中，外链播放器文档返回 200，两个公开视频的元数据请求和样例原页返回 412。这一轮没拿到稳定的匿名取流输入，不能把 412 归因于 DNS 或承诺原生播放可用。
- 保留官方内嵌与原页入口；不改全局 DNS，不把水源账号信息传给 B 站。

### 游客原生播放复测

- 在同一台 Windows 上用全新的 Chrome 配置打开 `BV18Syoz3ENe`，未登录，原页播放时间持续前进，音频和视频均已解码；媒体请求返回 206。外链播放器也拿到 DASH 音视频轨，但此次未确认其持续播放。此前的 412 没在本轮复现，不能归结为必须登录，或据此保证任何网络都能匿名取流。
- [PiliPlus 普通投稿取流](https://github.com/bggRGjQaUbCoE/PiliPlus/blob/217fb54f51f6764176319bbdedab2a7522d75401/lib/http/video.dart#L239-L297)走 WBI 播放接口，[分别交给播放器视频轨和音频轨](https://github.com/bggRGjQaUbCoE/PiliPlus/blob/217fb54f51f6764176319bbdedab2a7522d75401/lib/pages/video/controller.dart#L721-L779)。使用无 Cookie 的独立 HTTP 请求，按分 P 查 `cid` 后请求同一 WBI 接口，`BV18Syoz3ENe` 和 `av170001` 都返回了 DASH，FFmpeg 均成功解码两轨。前者的响应虽列出更高的候选档且能返回 `quality=64`，可用视频轨仍只有 `32`（480p）和 `16`（360p）；后者只给 `16`。画质菜单应从可用视频轨生成，不从候选列表生成。
- 用 Windows Release 随包的 `libmpv-2.dll` 独立验证了两轨合播：设定 1.5× 后，播放进度以约 1.42× 前进；从 480p 切 360p 后从原进度续播，仍有双声道并保持 1.5×。进一步用项目的 Dart 取流代码和 `media_kit` 调用同一后端，实际从 852 像素宽切到 640，仍有双声道并保持 1.5×；这不等于已在各端真机验证帖内控件。

### App 接入

- 普通 B 站视频卡点击后才调用 `lib/services/media/bilibili_playback.dart`。按链接的分 P 获取 `cid`，只接受普通游客返回的有效 HTTPS 音画轨，不尝试试看或登录。连续切换画质复用该次取得的轨道，保留播放进度、播放/暂停状态与倍速。
- 由 `lib/widgets/media_player/video/bilibili_video_player.dart` 单独承载 B 站双轨；不修改水源站内视频或 YouTube 播放器。取流、解码失败时回到官方 iframe，画质菜单也能手动切回官方播放器；原页入口始终保留。Web 保持官方嵌入。

### 帖内播放器界面

- B 站卡片标题放在视频上方并保留原页入口；去掉网页标题的站点尾缀，无法整理成正文的简介不展示。进度条、按钮和菜单使用应用的主题色。
- 倍速、画质和音量菜单由播放器接收结果，桌面控制栏随鼠标移出而隐藏时也能完成选择。公开弹幕默认开启，手动切换会保存；分 P 和字幕只有在对应数据可用时才显示。发弹幕、账号操作和会员画质不在游客播放范围内。

### B 站专用 DNS

- App 发出的 B 站请求，包括公开接口、封面和音视频 CDN，使用阿里云公共 DNS 的 HTTPS 接口查询 A / AAAA。不将水源或其他域名送交阿里云，不更改设备 DNS。B 站解析失败不会在这条路上偷偷改用系统解析。请求仍以原域名建立和校验 HTTPS；原生播放器通过本机临时路径按 Range 读取音视频。
- App 内打开 B 站原页和官方内嵌时，Windows 使用独立 WebView2 环境的按域名代理规则；支持反向绕过的 Android WebView，以及 iOS 17 / macOS 14 起的 WKWebView，使用各自的按域名代理配置。Linux、旧版 WebView 和 Web 版不支持该能力时可继续打开，并提示使用系统解析；外部浏览器的 DNS 始终由用户设备决定。
- 在 Windows 实测了阿里云解析、本机 CONNECT、Chromium 仅代理 B 站而让对照域名直连，以及真实样例的双声道、1.5× 和切档续播。Android ARM64 Debug 已构建；各端 WebView 的实机行为仍需验收。DNS 和 HTTP 412 是两回事，域名正确解析不保证平台会接受请求。
