"""从固定上游版本生成水源短代码表；运行时不访问 GitHub 或 Unicode。"""

import json
from pathlib import Path
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parents[1]
DISCOURSE = 'https://raw.githubusercontent.com/discourse/discourse-emojis/b805eda63e1768ea861ff2fe00cf30c2ce2c504b/dist/'
UNICODE = 'https://www.unicode.org/Public/17.0.0/emoji/emoji-test.txt'


def fetch(url):
    with urlopen(url, timeout=60) as response:
        return response.read().decode('utf-8')


def bare(text):
    return text.replace('\ufe0f', '')


def main():
    names, aliases, groups = [json.loads(fetch(DISCOURSE + key + '.json'))
                              for key in ('emojis', 'aliases', 'groups')]
    qualified, tone_templates = {}, {}
    for line in fetch(UNICODE).splitlines():
        data = line.partition('#')[0].strip()
        if not data:
            continue
        codes, status = (part.strip() for part in data.split(';'))
        if status != 'fully-qualified':
            continue
        glyph = ''.join(chr(int(cp, 16)) for cp in codes.split())
        qualified[bare(glyph)] = glyph
        # 只取单色肤色模板；肤色可能属于 ZWJ 左侧人物，也可能属于多个人物。
        light = '\U0001f3fb'
        if light in glyph and not any(0x1f3fc <= ord(c) <= 0x1f3ff for c in glyph):
            tone_templates[bare(glyph.replace(light, ''))] = glyph.replace(light, '~')

    glyphs = {}
    for row in names:
        value = ''.join(chr(int(c, 16)) for c in row['code'].split('-'))
        glyphs.setdefault(row['name'], qualified.get(bare(value), value))

    lines = ['// 由 tool/generate_noto_emoji.py 生成，请勿手改。',
             "const notoEmojiRows = r'''" ]
    seen = set()
    for group in groups:
        lines.append('@' + group['name'])
        for entry in group['icons']:
            name = entry['name']
            if name in seen or name not in glyphs:
                continue
            seen.add(name)
            glyph = glyphs[name]
            template = tone_templates.get(bare(glyph), '') if entry['tonable'] else ''
            lines.append('|'.join((name, glyph, template, ' '.join(aliases.get(name, [])))))
    assert seen == glyphs.keys()
    lines.extend(["''';", ''])
    (ROOT / 'lib/utils/noto_emoji_data.g.dart').write_text('\n'.join(lines), encoding='utf-8')


if __name__ == '__main__':
    main()
