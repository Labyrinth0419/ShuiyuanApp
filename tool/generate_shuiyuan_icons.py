"""将水源官方图标转换为各平台所需的资源尺寸。"""
from pathlib import Path
import xml.etree.ElementTree as ET

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "assets/images/shuiyuan_icon.png"
SVG_SOURCE = ROOT / "assets/logo.svg"


def save_png(image, path, size):
    target = ROOT / path
    target.parent.mkdir(parents=True, exist_ok=True)
    image.resize((size, size), Image.Resampling.LANCZOS).save(target)


def main():
    image = Image.open(SOURCE).convert("RGBA")
    densities = {"mdpi": 48, "hdpi": 72, "xhdpi": 96,
                 "xxhdpi": 144, "xxxhdpi": 192}
    for density, size in densities.items():
        for night in ("", "night-"):
            for variant in ("ic_launcher", "ic_launcher_modern"):
                save_png(image, f"android/app/src/main/res/mipmap-{night}{density}/{variant}.png", size)

    save_png(image, "android/app/src/main/res/drawable-nodpi/shuiyuan_foreground.png", 768)
    foreground = '''<?xml version="1.0" encoding="utf-8"?>
<inset xmlns:android="http://schemas.android.com/apk/res/android"
    android:insetLeft="16.67%" android:insetRight="16.67%"
    android:insetTop="16.67%" android:insetBottom="16.67%">
    <bitmap android:src="@drawable/shuiyuan_foreground" android:gravity="fill" />
</inset>
'''
    for name in ("ic_launcher_foreground", "ic_launcher_modern_foreground",
                 "ic_launcher_modern_light_foreground"):
        (ROOT / f"android/app/src/main/res/drawable/{name}.xml").write_text(foreground, encoding="utf-8")

    # 单色图标保留官方矢量轮廓，而不是沿用旧品牌的轮廓。
    paths = []
    for element in ET.parse(SVG_SOURCE).getroot():
        tag = element.tag.rsplit("}", 1)[-1]
        if tag == "path":
            paths.append(element.attrib["d"])
        elif tag == "circle":
            x, y, r = (float(element.attrib[key]) for key in ("cx", "cy", "r"))
            paths.append(f"M{x-r},{y}a{r},{r},0,1,0,{2*r},0a{r},{r},0,1,0,{-2*r},0")
    vector = ['<vector xmlns:android="http://schemas.android.com/apk/res/android"',
              ' android:width="108dp" android:height="108dp"',
              ' android:viewportWidth="120" android:viewportHeight="120">',
              '<group android:scaleX="0.65" android:scaleY="0.65" android:pivotX="60" android:pivotY="60">']
    vector += [f'<path android:fillColor="#FFFFFFFF" android:pathData="{path}" />' for path in paths]
    vector += ["</group>", "</vector>"]
    for folder, name in (("drawable", "ic_launcher_monochrome"),
                         ("drawable", "ic_launcher_modern_monochrome"),
                         ("drawable-night", "ic_launcher_monochrome")):
        (ROOT / f"android/app/src/main/res/{folder}/{name}.xml").write_text("\n".join(vector) + "\n", encoding="utf-8")

    for path in (ROOT / "ios/Runner/Assets.xcassets").glob("*.appiconset/*.png"):
        save_png(image, path, 1024)
    for size in (16, 32, 64, 128, 256, 512, 1024):
        save_png(image, f"macos/Runner/Assets.xcassets/AppIcon.appiconset/app_icon_{size}.png", size)
    for name in ("icon_default_preview", "icon_default_dark_preview",
                 "icon_modern_preview", "icon_modern_light_preview"):
        save_png(image, f"assets/images/{name}.png", 192)
    save_png(image, "flatpak/icons/com.github.labyrinth0419.shuiyuanapp.png", 512)
    save_png(image, "web/favicon.png", 32)
    for size in (192, 512):
        for maskable in ("", "-maskable"):
            save_png(image, f"web/icons/Icon{maskable}-{size}.png", size)
    image.save(ROOT / "windows/runner/resources/app_icon.ico", format="ICO",
               sizes=[(size, size) for size in (16, 24, 32, 48, 64, 128, 256)])


if __name__ == "__main__":
    main()
