# 水源内置彩色表情

- `NotoColorEmoji.ttf` 是 [googlefonts/noto-emoji](https://github.com/googlefonts/noto-emoji/blob/99701e07d3d1fe1bdbcdb14964547f0fd592966f/2D/fonts/NotoColorEmoji.ttf) 的未修改 2D 位图字体，Copyright 2022 Google Inc.，SIL OFL 1.1（`LICENSE`）。SHA-256：`15671215ab769fdc7162a045d56fd7d7e477c51b04e6b3c761d914d8fdd6cc44`。不另附 PNG；当前 Windows Flutter 引擎的 COLRv1 字形实测完全透明，不能直接用该文件的矢量版本替换。
- 水源仍使用 Discourse 短代码，图片地址按 `/images/emoji/noto/{名称}.png?v=16` 或 `…/{名称}/{肤色编号}.png?v=16` 生成。标准图片在 Flutter 内直接以随包字体显示；自定义表情不按名称猜测 Unicode。
- `python tool/generate_noto_emoji.py` 可重新生成映射；输入是 [Discourse 表情数据](https://github.com/discourse/discourse-emojis/tree/b805eda63e1768ea861ff2fe00cf30c2ce2c504b/dist) 与 Unicode 17.0 的全限定组合序列，许可见 `DATA_LICENSES.txt`。只有更新资源时才需要访问上游。
