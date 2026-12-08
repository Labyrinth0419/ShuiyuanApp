# 帖内 B 站播放器：倍速与清晰度

Windows 试用版反馈是「点击倍速后暂停」和「不能切换清晰度」，不是缺少倍速按钮。两者不宜归为同一个登录问题。

| 实现 | 谁负责控件 | 对水源 App 的参考 |
| --- | --- | --- |
| [acm-21 的 Discourse Onebox 插件](https://github.com/acm-21/discourse-onebox-bilibili/blob/ffcc3f6fc1fc87e2e494754afddd294883aa6ad7/plugin.rb#L28-L39) | Onebox 输出 B 站官方 iframe，没实现倍速或选画质的逻辑。 | 同类论坛方案；不是水源已安装该插件的证据。 |
| [bilibili-embed-renderer](https://github.com/zeffon/bilibili-embed-renderer/blob/130854c60e64ce8cdf805e6f81cadb6256871228/packages/react/src/index.tsx#L47-L73) | 把 `highQuality` 布尔值拼成 `high_quality=1/0`，仍由 B 站显示控件。 | 它没有枚举可选清晰度，也没处理倍速。现行[外链播放器文档](https://player.bilibili.com/)没有列出 `high_quality`、指定分辨率或设置倍速的 URL 参数，不能据此保证功能。 |
| [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus/blob/217fb54f51f6764176319bbdedab2a7522d75401/lib/plugin/pl_player/controller.dart#L1197-L1205) | 倍速直接调用自己播放器的 `setRate`；[清晰度选择](https://github.com/bggRGjQaUbCoE/PiliPlus/blob/217fb54f51f6764176319bbdedab2a7522d75401/lib/pages/video/controller.dart#L975-L1001)使用返回的视频轨、`acceptQuality` 和 `supportFormats`。 | 属于自建播放体验，不是给 iframe 加两个参数。只能选择实际可用的媒体档位；[B 站画质公告](https://www.bilibili.com/blackboard/activity-quality2pc.html)区分了片源支持和部分档位的会员权益。 |

## 当前证据与下一步

- App 只在封面挂播放点击；加载后用 WebView 替换封面，桌面交互遮罩仅在 macOS 开启。检查位置：`lib/widgets/content/discourse_html_content/builders/lazy_video_builder.dart` 和 `iframe_builder.dart`。这不等于已排除 Windows WebView2 的输入问题。
- 用未登录的 Edge 对比过从 App 导出的宿主页与仅移除 iframe sandbox 的对照。没有得到能在**持续播放时**点击真实倍速选项的稳定复现，不能证明暂停由登录、sandbox 或 B 站控件引起。
- 最有区分度的验证：同一台 Windows、同一视频、相同 B 站登录状态，在「App 帖内」「Edge 里的同一嵌入页」「B 站原页」分别点击 1.5×；记录菜单有没有展开、恢复播放后倍速是否生效、画质是否列出多个可选档位。只有 App 失败时先查 WebView2 点击命中与弹出菜单；两种嵌入都失败、原页正常时保留标题进原页，不因这条反馈接入 B 站账号或承诺高清。
