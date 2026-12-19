#!/usr/bin/env python3
"""Статические страницы XMDial из локальных ресурсов без обращения к сети."""
import argparse
import hashlib
import html
import io
import json
import plistlib
import re
import shutil
import struct
import zipfile
from pathlib import Path
from string import Template
from xml.etree import ElementTree as ET

SITE = Path(__file__).resolve().parent
REPO = SITE.parent
APP = REPO / "Sources/Resources"
PLIST = plistlib.loads((APP / "Info.plist").read_bytes())
VERSION = PLIST["CFBundleShortVersionString"]
BINARY = f"XMDial-{VERSION}-macOS-arm64.zip"
CHECKSUM = BINARY + ".sha256"
SOURCE = f"XMDial-{VERSION}-source.zip"
HOST = "https://kennardy.github.io/xmdial/"
GITHUB = "https://github.com/kennardy/xmdial"
NOTICES = {"LICENSE": "license.txt", "CLA.md": "cla.txt", "THIRD_PARTY_NOTICES.md": "notices.txt"}
GOOGLE_VERIFICATION = "google49cc33dc0e3bae69.html"
LANGUAGES = {
    "en": ("English", "en_US", "EN"),
    "de": ("Deutsch", "de_DE", "DE"),
    "es": ("Español", "es_ES", "ES"),
    "fr": ("Français", "fr_FR", "FR"),
    "it": ("Italiano", "it_IT", "IT"),
    "pt-BR": ("Português (Brasil)", "pt_BR", "PT"),
    "hi": ("हिन्दी", "hi_IN", "HI"),
    "ja": ("日本語", "ja_JP", "JA"),
    "ko": ("한국어", "ko_KR", "KO"),
    "ru": ("Русский", "ru_RU", "RU"),
    "zh-Hans": ("简体中文", "zh_CN", "简"),
    "zh-Hant": ("繁體中文", "zh_TW", "繁"),
}
PANELS = [
    ("home", "Noise control", "headphones"),
    ("eq", "Equalizer", "adjustments"),
    ("spatial", "Spatial Audio", "player-play"),
    ("stats", "Battery", "battery-3"),
    ("gestures", "Gestures", "hand-click"),
]
APPLE = {"en": "en-us", "ru": "ru-ru", "de": "de-de", "es": "es-es", "fr": "fr-fr",
         "it": "it-it", "pt-BR": "pt-br", "ja": "ja-jp", "ko": "ko-kr",
         "zh-Hans": "zh-cn", "zh-Hant": "zh-tw", "hi": "en-in"}
TOUCH = "touch-controls"
# Адрес раздела, экран приложения, подпись и глава руководства Sony WH-1000XM6.
GUIDES = {
    "sony-sound-connect-mac": ("home", "Noise control", "TP1001856857"),
    "equalizer": ("eq", "Equalizer", "TP1001856857"),
    "noise-cancelling": ("home", "Noise control", "TP1001872734"),
    "auto-power-off": ("power", "Power", "TP1001856801"),
    "multipoint": ("sources", "Sources", "TP1001863603"),
    TOUCH: ("gestures", "Gestures", "TP1001856848"),
}
SHELL = Template((SITE / "shell.html").read_text(encoding="utf-8"))
GUIDE = Template((SITE / "guide.html").read_text(encoding="utf-8"))
TOUCH_SECTIONS = Template((SITE / "touch.html").read_text(encoding="utf-8"))
HOWTO = Template((SITE / "howto.html").read_text(encoding="utf-8"))
DIRECTORY = Template((SITE / "directory.html").read_text(encoding="utf-8"))
TEMPLATE = Template((SITE / "page.html").read_text(encoding="utf-8"))
VERIFICATION = Template((SITE / "verification.html").read_text(encoding="utf-8"))
escape = html.escape


def path_for(lang):
    return "" if lang == "en" else f"{lang}/"


URLS = {lang: HOST + path_for(lang) for lang in LANGUAGES}
ALTERNATES = {**URLS, "x-default": URLS["en"]}


def verify_downloads(folder):
    """Проверяем именно те байты, которые попадут в локальное превью."""
    data = {name: (folder / name).read_bytes() for name in (BINARY, CHECKSUM, SOURCE)}
    expected = hashlib.sha256(data[BINARY]).hexdigest()
    if data[CHECKSUM].decode("ascii").strip().split() != [expected, BINARY]:
        raise ValueError(f"Неверная контрольная сумма или имя архива в {CHECKSUM}")
    with zipfile.ZipFile(io.BytesIO(data[BINARY])) as app:
        prefix = "XMDial.app/Contents/"
        info = plistlib.loads(app.read(prefix + "Info.plist"))
        if info != PLIST or app.testzip():
            raise ValueError(f"Ошибка ZIP или неверный Info.plist в {BINARY}")
        for src, name in (("LICENSE", "LICENSE.txt"), ("CLA.md", "CLA.txt"),
                          ("THIRD_PARTY_NOTICES.md", "THIRD_PARTY_NOTICES.md")):
            if app.read(prefix + "Resources/" + name) != (REPO / src).read_bytes():
                raise ValueError(f"В {BINARY} неактуальный текст {src}")
        executable = app.read(prefix + "MacOS/" + PLIST["CFBundleExecutable"])
        if executable[:8] != struct.pack("<II", 0xFEEDFACF, 0x0100000C):
            raise ValueError("Не найден исполняемый Mach-O для arm64")
    with zipfile.ZipFile(io.BytesIO(data[SOURCE])) as source:
        if source.testzip():
            raise ValueError(f"Ошибка ZIP в {SOURCE}")
        required = [*NOTICES, "CONTRIBUTING.md",
                    "scripts/Artwork.swift", "scripts/check-locales.py"]
        required += [str(p.relative_to(REPO)) for p in (REPO / "scripts").glob("*.sh")]
        required += [str(p.relative_to(REPO)) for tree in ("Sources", "Vendor/SonyHeadTracker") for p in (REPO / tree).rglob("*")
                     if p.is_file() and not p.name.startswith(".")]
        for path in required:
            if source.read("xmdial/" + path) != (REPO / path).read_bytes():
                raise ValueError(f"{SOURCE} не соответствует проекту, см. {path}")
        if not source.read("xmdial/README.md"):
            raise ValueError(f"В {SOURCE} нет README.md")
    return data


def app_strings(lang):
    file = APP / f"{lang}.lproj/Localizable.strings"
    labels = {}
    for line in file.read_text(encoding="utf-8").splitlines():
        if not line.strip() or line.startswith("//"):
            continue
        key, value = line.removesuffix(";").split(" = ", 1)
        labels[json.loads(key)] = escape(json.loads(value))
    return labels


def read_locale(lang, folder="locales"):
    return json.loads((SITE / folder / f"{lang}.json").read_text(encoding="utf-8"))


def icon(name):
    svg = (SITE / "icons" / f"{name}.svg").read_text(encoding="utf-8")
    return svg.strip().replace("<svg", '<svg aria-hidden="true" focusable="false"', 1)


def panels(lang, strings, copy, assets):
    links, slides = [], []
    for index, (key, label, glyph) in enumerate(PANELS):
        name = strings[label]
        file = f"screens/{lang}-{key}.webp"
        if not (SITE / "assets" / file).is_file():
            raise ValueError(f"Нет снимка {file}")
        src = assets + file
        links.append(f'''<a href="{src}" class="feature" data-panel="{key}">
          {icon(glyph)}
          <span><strong>{name}</strong><span>{copy[key]}</span></span>
          {icon("chevron-right")}
        </a>''')
        slides.append(f'''<a href="{src}" id="panel-{key}" class="slide"{' hidden' if index else ''}>
          <img src="{src}" alt="XMDial · {name}" width="708" loading="lazy" decoding="async">
        </a>''')
    return "\n".join(links), "\n".join(slides)


def metadata(lang, copy, slug):
    if slug:
        article = {
            "@context": "https://schema.org",
            "@type": "TechArticle",
            "headline": copy["heading"],
            "description": copy["description"],
            "inLanguage": lang,
            "url": f"{URLS[lang]}{slug}/",
            "image": f"{HOST}assets/screens/{lang}-{GUIDES[slug][0]}.webp",
            "about": {"@type": "SoftwareApplication", "name": "XMDial", "url": URLS[lang]},
        }
        return json.dumps(article, ensure_ascii=False, indent=2).replace("<", "\\u003c")
    app = {
        "@context": "https://schema.org",
        "@type": "SoftwareApplication",
        "name": "XMDial",
        "description": copy["description"],
        "url": URLS[lang],
        "inLanguage": list(LANGUAGES),
        "softwareVersion": VERSION,
        "releaseNotes": "\n".join(copy["changes"]),
        "operatingSystem": f'macOS {PLIST["LSMinimumSystemVersion"]}+',
        "processorRequirements": "Apple Silicon (arm64)",
        "applicationCategory": "UtilitiesApplication",
        "isAccessibleForFree": True,
        "offers": {"@type": "Offer", "price": "0", "priceCurrency": "USD"},
        "image": HOST + "assets/social.png",
        "screenshot": [f"{HOST}assets/screens/{lang}-{key}.webp" for key, _, _ in PANELS],
        "license": HOST + "assets/notices/license.txt",
        "sameAs": GITHUB,
    }
    return json.dumps(app, ensure_ascii=False, indent=2).replace("<", "\\u003c")


def waveform():
    """Семейство кривых Безье для затухающей волны за наушниками."""
    wave = ['<svg aria-hidden="true" class="wave" viewBox="0 0 1600 800" preserveAspectRatio="none" fill="none">']
    for i in range(46):
        f = i / 45
        y = lambda a, b: round(a * (1 - f) + b * f)
        wave.append(f'<path d="M-20 {y(594, 731)} C300 {y(707, 570)} 530 {y(791, 773)} 865 {y(412, 690)}'
                    f' S1230 {y(794, 778)} 1620 {y(102, 507)}"/>')
    wave.append("</svg>")
    return "".join(wave)


def guide_labels(item):
    return sorted(re.findall(r"\{([^{}]+)\}", " ".join([*item["steps"], item["answer"]])))


def read_guides(lang):
    content = read_locale(lang, "guides")
    if set(content) != (set(GUIDES) - {TOUCH}) | {"guides", "instructions"}:
        raise ValueError(f"Неверный список инструкций: guides/{lang}.json")
    original = read_locale("en", "guides")
    for slug in GUIDES:
        if slug == TOUCH:
            continue
        item = content[slug]
        keys = {"link", "title", "heading", "intro", "question", "answer"}
        if (set(item) != keys | {"steps"} or not isinstance(item["steps"], list)
                or len(item["steps"]) < 3 or not all(isinstance(t, str) and t.strip()
                    for t in [content["guides"], content["instructions"],
                              *(item[k] for k in keys), *item["steps"]])):
            raise ValueError(f"Неполный текст инструкции {lang}/{slug}")
        if guide_labels(item) != guide_labels(original[slug]):
            raise ValueError(f"Проверьте названия элементов интерфейса в {lang}/{slug}")
        item["description"] = item["intro"]
    content[TOUCH] = read_locale(lang, "guide")
    return content


def instruction(text, strings):
    # Названия кнопок подставляются из того же перевода, что и в приложении.
    return re.sub(r"\{([^{}]+)\}", lambda m: f"<strong>{strings[m[1]]}</strong>", escape(text))


def page(lang, raw, guides, local, published=False, slug=""):
    suffix = f"{slug}/" if slug else ""
    base = ("../" if lang != "en" else "") + ("../" if slug else "")
    filename = "index.html" if local else ""
    if slug:
        raw = {**raw, **guides[slug]}
    assets = base + "assets/"
    locale, og, code = LANGUAGES[lang]
    strings = app_strings(lang)
    copy = {key: escape(value) for key, value in raw.items() if isinstance(value, str)}
    if not (local or published):
        copy["action"] = copy["install"]
    language_links = []
    for tag, (name, _, _) in LANGUAGES.items():
        current = ' aria-current="page"' if lang == tag else ""
        # Ссылки с именем файла открываются также без HTTP-сервера.
        href = base + path_for(tag) + suffix + filename or "./"
        language_links.append(
            f'<a lang="{tag}" hreflang="{tag}" href="{href}"{current}>'
            f'{name}{icon("check") if current else ""}</a>')
    alternates = "\n  ".join(
        f'<link rel="alternate" hreflang="{tag}" href="{url}{suffix}">' for tag, url in ALTERNATES.items())
    other_og = "\n  ".join(f'<meta property="og:locale:alternate" content="{tag}">'
                            for _, tag, _ in LANGUAGES.values() if tag != og)
    sibling = "../" if slug else ""
    links = "\n".join(
        f'<a href="{sibling}{key}/{filename}">{escape(guides[key]["link"])}{icon("arrow-right")}</a>'
        for key in GUIDES if key != slug)
    directory = DIRECTORY.substitute(guides=escape(guides["guides"]), links=links)
    values = dict(
        **copy, lang=lang, code=code, current_locale=locale, og=og, github=GITHUB,
        alternate=alternates, other_og=other_og, canonical=URLS[lang] + suffix,
        host=HOST, assets=assets, schema=metadata(lang, raw, slug),
        languages="\n".join(language_links), language=strings["Select your language"],
        home_url=sibling + filename if slug else "",
        guides=escape(guides["guides"]), directory=directory,
        kind="article" if slug else "website",
        disclaimer=strings["Independent software. Not affiliated with Sony."],
        toggle=strings["Play / Pause"],
        readme=GITHUB + "/blob/main/README" + ("" if lang == "en" else "." + lang) + ".md",
        contributing="CONTRIBUTING.md" if lang == "ru" else ".github/CONTRIBUTING.md",
        contributing_lang="ru" if lang == "ru" else "en",
    )
    if slug:
        panel, label, chapter = GUIDES[slug]
        image = f"{assets}screens/{lang}-{panel}.webp"
        values.update(preload=image, screen=image, screen_label=strings[label],
                      back=escape(guides[TOUCH]["back"]),
                      sony=f"https://helpguide.sony.net/mdr/2984/v1/en/contents/{chapter}.html")
        if slug == TOUCH:
            values.update(native_label=strings["Via macOS"], skipped_label=strings["No command sent"])
            values["sections"] = TOUCH_SECTIONS.substitute(values)
        else:
            values.update(instructions=escape(guides["instructions"]),
                          steps="\n".join(f"<li>{instruction(t, strings)}</li>" for t in raw["steps"]),
                          answer=instruction(raw["answer"], strings))
            values["sections"] = HOWTO.substitute(values)
        content = GUIDE.substitute(values)
    else:
        values.update(landing(lang, raw, strings, assets, base, copy, local, published))
        values.update(preload=assets + "headphones.webp", guide_link=f"{TOUCH}/{filename}",
                      guide_cta=escape(guides[TOUCH]["link"]))
        content = TEMPLATE.substitute(values)
    result = SHELL.substitute(values, content=content)
    return re.sub(r'\{icon:([a-z0-9-]+)\}', lambda match: icon(match.group(1)), result)


def landing(lang, raw, strings, assets, base, copy, local, published):
    links, slides = panels(lang, strings, copy, assets)
    faq = "\n".join(
        f'<details><summary>{escape(q)}{icon("plus")}</summary><p>{escape(a)}</p></details>'
        for q, a in raw["qa"])
    if local or published:
        downloads = base + "downloads/" if local else f"{GITHUB}/releases/download/v{VERSION}/"
        source_url = downloads + SOURCE if local else f"{GITHUB}/archive/refs/tags/v{VERSION}.zip"
        package = (f'<a class="button primary" href="{downloads}{BINARY}" download>'
                   f'{icon("download")}{copy["download"]}</a>')
        source = f'<a class="source" href="{source_url}" download>{icon("brand-github")}{copy["source"]}</a>'
        verification = VERIFICATION.substitute(
            copy, checksum_url=downloads + CHECKSUM, checksum=CHECKSUM,
            copied=strings["Copied"], failed=strings["Copy failed"])
    else:
        package = (f'<a class="button primary" href="{GITHUB}/releases">'
                   f'GitHub Releases {icon("arrow-up-right")}</a>')
        source = f'<a class="source" href="{GITHUB}/tree/main">{icon("brand-github")}{copy["source"]}</a>'
        verification = ""
    return dict(
        version=VERSION, wave=waveform(), panel_links=links, slides=slides,
        changes_title=copy["whats_new"].replace("{version}", VERSION),
        change_items="\n".join(f"<li>{escape(item)}</li>" for item in raw["changes"]),
        question_list=faq, package=package, source_link=source,
        availability="" if local or published else f'<p class="availability">{copy["public"]}</p>',
        apple_url=f"https://support.apple.com/{APPLE[lang]}/102445",
        verification=verification, model=PLIST["LSMinimumSystemVersion"].split(".")[0],
        tap=strings["Double tap"], swipe_left=strings["Swipe back"], swipe_right=strings["Swipe forward"],
        prev=strings["Previous track"], next=strings["Next track"],
        play=strings["Play"], pause=strings["Pause"],
    )


def sitemap(out):
    root = ET.Element("urlset", {"xmlns": "http://www.sitemaps.org/schemas/sitemap/0.9",
                                "xmlns:xhtml": "http://www.w3.org/1999/xhtml"})
    for suffix in ("", *(slug + "/" for slug in GUIDES)):
        for url in URLS.values():
            item = ET.SubElement(root, "url")
            ET.SubElement(item, "loc").text = url + suffix
            for lang, alt in ALTERNATES.items():
                ET.SubElement(item, "xhtml:link", rel="alternate", hreflang=lang, href=alt + suffix)
    ET.indent(root)
    ET.ElementTree(root).write(out / "sitemap.xml", encoding="utf-8", xml_declaration=True)


def build(out, downloads, published=False):
    if set(LANGUAGES) != {p.stem for p in APP.glob("*.lproj")}:
        raise ValueError("Нужно синхронизировать языки сайта и приложения")
    files = verify_downloads(downloads) if downloads else {}
    texts = {lang: read_locale(lang) for lang in LANGUAGES}
    guide_keys = read_locale("en", "guide").keys()
    pages = {}
    for lang, raw in texts.items():
        if raw.keys() != texts["en"].keys() or not all(raw.values()):
            raise ValueError(f"Не все строки заполнены в {lang}.json")
        if (raw["whats_new"].count("{version}") != 1 or not isinstance(raw["changes"], list)
                or not all(isinstance(item, str) and item.strip() for item in raw["changes"])):
            raise ValueError(f"Проверьте описание обновления в {lang}.json")
        guides = read_guides(lang)
        notes = guides[TOUCH]
        if notes.keys() != guide_keys or not all(notes.values()):
            raise ValueError(f"Не все строки заполнены в guide/{lang}.json")
        pages[path_for(lang)] = page(lang, raw, guides, bool(files), published)
        for slug in GUIDES:
            pages[f"{path_for(lang)}{slug}/"] = page(lang, raw, guides, bool(files), published, slug)
    if out.resolve() in [REPO, SITE, *REPO.parents] or SITE in out.resolve().parents:
        raise ValueError("Для сайта укажите отдельный каталог вне site/")
    if out.exists() and any(out.iterdir()) and not (out / ".xmdial-site").is_file():
        raise ValueError(f"Каталог {out} уже занят. Выберите другой.")
    if not files and (out / "downloads").exists():
        raise ValueError("В каталоге есть локальные загрузки. Для публичного сайта укажите новый каталог.")
    out.mkdir(parents=True, exist_ok=True)
    (out / ".xmdial-site").touch()
    (out / ".nojekyll").touch()
    shutil.copytree(SITE / "assets", out / "assets", dirs_exist_ok=True,
                    ignore=shutil.ignore_patterns(".*"))
    for src, name in NOTICES.items():
        shutil.copyfile(REPO / src, out / "assets" / "notices" / name)
    shutil.copyfile(SITE / GOOGLE_VERIFICATION, out / GOOGLE_VERIFICATION)
    if files:
        (out / "downloads").mkdir(exist_ok=True)
        for name, data in files.items():
            (out / "downloads" / name).write_bytes(data)
    for path, markup in pages.items():
        destination = out / path / "index.html"
        destination.parent.mkdir(parents=True, exist_ok=True)
        destination.write_text(markup, encoding="utf-8")
    sitemap(out)
    print(f"XMDial {VERSION} · {len(LANGUAGES)} языков · {len(pages)} стр. · {out / 'index.html'}")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("--out", type=Path, required=True, help="Пустая папка или результат предыдущей сборки")
    mode = cli.add_mutually_exclusive_group()
    mode.add_argument("--published", action="store_true", help="Ссылаться на ZIP и SHA-256 опубликованного тега")
    mode.add_argument("--downloads", type=Path, help="Для локального превью укажите папку с ZIP, SHA-256 и исходниками")
    args = cli.parse_args()
    build(args.out, args.downloads, args.published)
