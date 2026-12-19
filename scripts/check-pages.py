#!/usr/bin/env python3
"""Проверка сгенерированных страниц в подкаталоге GitHub Pages, включая локальное превью."""

import argparse
import json
import plistlib
import re
from html.parser import HTMLParser
from pathlib import Path
from urllib.parse import unquote, urlsplit
from xml.etree import ElementTree

PROJECT = Path(__file__).resolve().parents[1]
BASE = "https://kennardy.github.io/xmdial/"
GITHUB = "https://github.com/kennardy/xmdial"
ARTICLES = ("touch-controls", "sony-sound-connect-mac", "equalizer", "noise-cancelling",
            "auto-power-off", "multipoint")
GOOGLE_VERIFICATION = "google49cc33dc0e3bae69.html"


def require(condition, message):
    if not condition:
        raise SystemExit(message)


class Page(HTMLParser):
    def __init__(self, path):
        super().__init__()
        self.path = path
        self.tags = []
        self.title = ""
        self.in_title = False
        self.in_schema = False
        self.schema = ""
        self.feed(path.read_text(encoding="utf-8"))
        self.close()

    def handle_starttag(self, tag, attrs):
        self.tags.append((tag, dict(attrs)))
        if tag == "title":
            self.in_title = True
        if tag == "script" and dict(attrs).get("type") == "application/ld+json":
            self.in_schema = True

    def handle_data(self, data):
        if self.in_title:
            self.title += data
        if self.in_schema:
            self.schema += data

    def handle_endtag(self, tag):
        if tag == "title":
            self.in_title = False
        if tag == "script":
            self.in_schema = False

    def find(self, tag, **filters):
        return [attrs for name, attrs in self.tags
                if name == tag and all(attrs.get(k) == v for k, v in filters.items())]

    def one(self, tag, **filters):
        matches = self.find(tag, **filters)
        require(len(matches) == 1, f"{self.path}: ожидается один элемент {tag} {filters}")
        return matches[0]

    def validate_links(self, root, translations, pages):
        destinations = set()
        for tag, attrs in self.tags:
            if tag not in ("a", "link", "img", "source", "script", "video"):
                continue
            url = attrs.get("src") or attrs.get("href")
            if not url:
                continue
            link = urlsplit(url)
            if link.scheme in ("https", "mailto", "data"):
                continue
            require(not link.scheme and not url.startswith("/"),
                    f"{self.path}: адрес не работает в подкаталоге проекта: {url}")
            target = self.path if not link.path else (self.path.parent / unquote(link.path)).resolve()
            if target.is_dir():
                target = target / "index.html"
            require(root in target.parents and target.is_file(), f"{self.path}: неверная ссылка {url}")
            if link.fragment and target in pages:
                require(any(attr.get("id") == unquote(link.fragment) for _, attr in pages[target].tags), f"{self.path}: отсутствует якорь {url}")
            if tag == "a":
                destinations.add(target)
        missing = translations - destinations - {self.path}
        require(not missing, f"{self.path}: нет обычных ссылок на страницы {missing}")


def check_readmes(paths, version, package):
    names = {code: "README.md" if code == "en" else f"README.{code}.md" for code in paths}
    expected = set(names.values())
    actual = {file.name for file in PROJECT.glob("README*.md")}
    require(actual == expected, f"Набор README не совпадает с языками приложения: {sorted(actual ^ expected)}")
    for code, name in names.items():
        text = (PROJECT / name).read_text(encoding="utf-8")
        links = set(re.findall(r"\]\(([^)\s]+)\)", text))
        home = BASE + paths[code]
        required = (expected - {name}) | {home, home + "#install", home + "#guides"}
        required.update(home + section + "/" for section in ARTICLES)
        require(required <= links, f"{name}: отсутствуют ссылки {sorted(required - links)}")
        require(text.count('<a name="privacy"></a>') == 1, f"{name}: проверьте якорь раздела #privacy")
        locale = json.loads((PROJECT / "site" / "locales" / f"{code}.json").read_text(encoding="utf-8"))
        title = locale["whats_new"].replace("{version}", version)
        require(f"<summary>{title}</summary>" in text and
                all(f"- {item}" in text.splitlines() for item in locale["changes"]),
                f"{name}: описание обновления {version} расходится с сайтом")
        require(f"`{package}`" in text and f"shasum -a 256 -c {package}.sha256" in text
                and f"scripts/package.sh v{version}" in text.splitlines(),
                f"{name}: сверьте имя архива, проверку SHA-256 и команду сборки с версией {version}")
    return names


def check(root, published=False):
    notices = root / "assets/notices"
    for source, dest in (("LICENSE", "license.txt"), ("CLA.md", "cla.txt"),
                         ("THIRD_PARTY_NOTICES.md", "notices.txt")):
        require((notices / dest).read_bytes() == (PROJECT / source).read_bytes(),
                f"На сайте другая редакция документа {source}")
    locales = {path.stem for path in (PROJECT / "Sources/Resources").glob("*.lproj")}
    require("en" in locales, "Не найдены локализации приложения")
    paths = {code: ("" if code == "en" else f"{code}/") for code in sorted(locales)}
    info = plistlib.loads((PROJECT / "Sources/Resources/Info.plist").read_bytes())
    version = info["CFBundleShortVersionString"]
    package = f"XMDial-{version}-macOS-arm64.zip"
    archive = f"{GITHUB}/releases/download/v{version}/{package}"
    source_url = f"{GITHUB}/archive/refs/tags/v{version}.zip"
    readmes = check_readmes(paths, version, package)
    groups = {}
    files = {}
    for suffix in ("", *(section + "/" for section in ARTICLES)):
        urls = {lang: BASE + path + suffix for lang, path in paths.items()}
        expected = {**urls, "x-default": urls["en"]}
        targets = {lang: root / path / suffix / "index.html" for lang, path in paths.items()}
        for lang, url in urls.items():
            groups[url] = expected
            files[targets[lang]] = (lang, url, set(targets.values()))
    verification = root / GOOGLE_VERIFICATION
    require(verification.is_file() and verification.read_bytes() == (PROJECT / "site" / GOOGLE_VERIFICATION).read_bytes(),
            f"Отсутствует или повреждён файл подтверждения {GOOGLE_VERIFICATION}")
    require(set(root.rglob("*.html")) == set(files) | {verification}, "Состав страниц не совпадает со списком разделов")
    entries = ElementTree.parse(root / "sitemap.xml").findall("{*}url")
    locations = [item.findtext("{*}loc") for item in entries]
    require(sorted(locations) == sorted(groups), "Карта сайта не совпадает с локализациями")
    for item in entries:
        url = item.findtext("{*}loc")
        pairs = [(link.get("hreflang"), link.get("href")) for link in item.findall("{*}link")]
        require(len(pairs) == len(groups[url]) and dict(pairs) == groups[url],
                f"Неверные переводы в карте сайта: {url}")
    titles, descriptions = set(), set()
    pages = {file: Page(file) for file in files}
    for file, (lang, url, translations) in files.items():
        page = pages[file]
        expected = groups[url]
        require(page.one("html").get("lang") == lang, f"{file}: неверный lang")
        page.one("h1")
        page.one("section", id="guides")
        page.one("a", href=f"{GITHUB}/blob/main/{readmes[lang]}")
        license_link = page.one("a", rel="license", hreflang="en")
        require((file.parent / license_link["href"]).resolve() == notices / "license.txt",
                f"{file}: ссылка ведёт не к лицензии проекта")
        require(any((file.parent / link["href"]).resolve() == notices / "cla.txt"
                    for link in page.find("a", hreflang="en") if link.get("href", "").endswith("cla.txt")),
                f"{file}: нет ссылки на соглашение с авторами изменений")
        page.one("title")
        page.one("meta", name="viewport")
        require(page.one("link", rel="canonical").get("href") == url,
                f"{file}: неверный canonical")
        links = [(a["hreflang"], a.get("href")) for a in page.find("link", rel="alternate")
                 if "hreflang" in a]
        require(len(links) == len(expected) and dict(links) == expected,
                f"{file}: неполный или противоречивый набор hreflang")
        desc = page.one("meta", name="description").get("content", "").strip()
        require(page.title.strip() and page.title not in titles, f"{file}: нет уникального title")
        require(desc and desc not in descriptions, f"{file}: нет уникального description")
        titles.add(page.title)
        descriptions.add(desc)
        require(page.one("meta", property="og:url").get("content") == url,
                f"{file}: og:url не совпадает с canonical")
        image = page.one("meta", property="og:image").get("content", "")
        require(image.startswith(BASE) and (root / image[len(BASE):]).is_file(),
                f"{file}: отсутствует изображение для ссылки {image}")
        page.one("script", type="application/ld+json")
        schema = json.loads(page.schema)
        kind = "SoftwareApplication" if url == BASE + paths[lang] else "TechArticle"
        require(schema.get("@type") == kind and schema.get("url") == url and schema.get("description") == desc,
                f"{file}: JSON-LD не совпадает со страницей")
        if kind == "SoftwareApplication":
            page.one("section", id="install")
            page.one("details", id="whats-new")
            page.one("section", id="faq")
            page.one("details", id="privacy")
            page.one("a", href=f"{GITHUB}/blob/main/{readmes[lang]}#privacy")
            contributor = "CONTRIBUTING.md" if lang == "ru" else ".github/CONTRIBUTING.md"
            page.one("a", href=f"{GITHUB}/blob/main/{contributor}", hreflang="ru" if lang == "ru" else "en")
            require(schema.get("softwareVersion") == version, f"{file}: неверная версия приложения")
            if published:
                for href in (archive, archive + ".sha256", source_url):
                    require("download" in page.one("a", href=href), f"{file}: нет загрузки {href}")
                require(f"shasum -a 256 -c {package}.sha256" in file.read_text(encoding="utf-8"),
                        f"{file}: устаревшая команда проверки SHA-256")
        else:
            require(schema.get("inLanguage") == lang and schema.get("headline"), f"{file}: неверный язык или заголовок")
            screen = page.one("link", rel="preload", **{"as": "image"})["href"]
            target = (file.parent / screen).resolve()
            require(target.name.startswith(lang + "-") and
                    schema.get("image") == BASE + target.relative_to(root).as_posix(),
                    f"{file}: снимок не соответствует языку или разметке статьи")
            page.one("img", src=screen)
            if not url.endswith("/touch-controls/"):
                page.one("ol", **{"class": "walkthrough"})
                require(len(page.find("li")) >= 3, f"{file}: недостаточно шагов")
        related = {path for path, (code, _, _) in files.items() if code == lang}
        page.validate_links(root, translations | related, pages)
    print(f"Проверено страниц: {len(files)}, README: {len(readmes)}. Языки, ссылки, Open Graph и sitemap.xml согласованы.")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("--published", action="store_true", help="Проверить прямые ссылки на файлы релиза")
    args = parser.parse_args()
    check(args.directory.resolve(), args.published)
