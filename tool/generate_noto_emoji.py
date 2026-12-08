"""从固定上游版本生成水源短代码表与 CLDR 中英搜索词表；运行时不访问 GitHub 或 Unicode。"""

import json
import re
from pathlib import Path
from urllib.request import urlopen

ROOT = Path(__file__).resolve().parents[1]
DISCOURSE = 'https://raw.githubusercontent.com/discourse/discourse-emojis/b805eda63e1768ea861ff2fe00cf30c2ce2c504b/dist/'
UNICODE = 'https://www.unicode.org/Public/17.0.0/emoji/emoji-test.txt'
CLDR = 'https://raw.githubusercontent.com/unicode-org/cldr-json/47.0.0/cldr-json/'

# 英文低信息量停用词，避免拉大词表并干扰精确匹配
_EN_STOP = {
    'a', 'an', 'and', 'at', 'by', 'face', 'for', 'from', 'in', 'of', 'on',
    'or', 'the', 'to', 'with',
}
# 中文单字极高泛化词（如"脸"），在关键词中徒增噪音
_ZH_STOP = {'脸', '标志', '符号'}
_EN_TOKEN_RE = re.compile(r'[a-z0-9]+')


def fetch(url):
    with urlopen(url, timeout=60) as response:
        return response.read().decode('utf-8')


def bare(text):
    return text.replace('\ufe0f', '')


def load_cldr(lang):
    """合并 annotations 与 annotationsDerived，按 bare(glyph) 索引。"""
    merged = {}
    for pkg, folder, key in (
        ('cldr-annotations-full', 'annotations', 'annotations'),
        ('cldr-annotations-derived-full', 'annotationsDerived', 'annotationsDerived'),
    ):
        url = f'{CLDR}{pkg}/{folder}/{lang}/annotations.json'
        data = json.loads(fetch(url))[key]['annotations']
        for glyph, entry in data.items():
            merged.setdefault(bare(glyph), entry)
    return merged


def refine_zh(entry):
    if not entry:
        return '', []
    core = (entry.get('tts') or [''])[0].strip().replace('|', '')
    # 去掉冒号类肤色/说明噪音，保留主短名
    extras = []
    for raw in entry.get('default') or []:
        w = raw.strip().replace('|', '').replace(',', '')
        if not w or w == core or w in _ZH_STOP:
            continue
        # 已被核心名包含的词无需重复存储（中文子串可直接命中核心名）
        if core and w in core:
            continue
        if w not in extras:
            extras.append(w)
    # 若某较长扩展词已经完整包含核心名，且其余部分已被其他短词覆盖，剔除冗余
    pruned = []
    for w in extras:
        if core and core in w and len(w) <= len(core) + 1:
            continue
        pruned.append(w)
    return core, pruned


def refine_en(entry, known_tokens):
    if not entry:
        return []
    words = []
    seen = set(known_tokens)
    for src in (entry.get('tts') or []) + (entry.get('default') or []):
        for tok in _EN_TOKEN_RE.findall(src.lower()):
            if len(tok) <= 1 or tok in _EN_STOP or tok in seen:
                continue
            seen.add(tok)
            words.append(tok)
    return words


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

    cldr_zh = load_cldr('zh')
    cldr_en = load_cldr('en')

    lines = ['// 由 tool/generate_noto_emoji.py 生成，请勿手改。',
             "const notoEmojiRows = r'''" ]
    kw_lines = ['// 由 tool/generate_noto_emoji.py 生成，请勿手改。',
                '// 格式：name|zhCore|zhExtra(逗号分隔)|enExtra(空格分隔)',
                "const notoEmojiKeywordRows = r'''"]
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
            alias_list = aliases.get(name, [])
            lines.append('|'.join((name, glyph, template, ' '.join(alias_list))))

            key = bare(glyph)
            zh_core, zh_extra = refine_zh(cldr_zh.get(key))
            known_en = set(_EN_TOKEN_RE.findall(name.lower()))
            for a in alias_list:
                known_en.update(_EN_TOKEN_RE.findall(a.lower()))
            en_extra = refine_en(cldr_en.get(key), known_en)
            if zh_core or zh_extra or en_extra:
                kw_lines.append('|'.join((
                    name,
                    zh_core,
                    ','.join(zh_extra),
                    ' '.join(en_extra),
                )))
    assert seen == glyphs.keys()
    lines.extend(["''';", ''])
    kw_lines.extend(["''';", ''])
    (ROOT / 'lib/utils/noto_emoji_data.g.dart').write_text('\n'.join(lines), encoding='utf-8')
    (ROOT / 'lib/utils/noto_emoji_keywords.g.dart').write_text('\n'.join(kw_lines), encoding='utf-8')


if __name__ == '__main__':
    main()
