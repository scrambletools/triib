#!/usr/bin/env python3
"""triib's website in every language the app speaks.

The English pages in site/ are the source. Their text is found block by
block, a paragraph, heading, list item, table cell, caption or link with
its inline markup, and the alt, title and aria-label of what has them;
each language's site/i18n/LANG.json gives those blocks translated, keyed
by a hash of the English. The build writes English at the root and each
language under LANG/, with a language menu, the page's other languages
for search engines, and right to left where the language reads so.

  site-i18n.py extract           writes site/i18n/en.json, the source
  site-i18n.py check [LANG...]   says what each language lacks or breaks
  site-i18n.py build OUT RELEASE PKGBUILD
                                 writes the pages into OUT

The build fills in the download table from RELEASE, the latest release
as GitHub's API describes it: the release number the pages show, each
row's links from the files the release has, and the processors the Arch
row names from PKGBUILD, the release's own. A row whose files the
release lacks is left out.

In the catalog, a tag with attributes stands as a short name, such as
<a1>...</a1> for the block's first link, which the build puts back from
the English, and release numbers such as 2.2.2 stand as {v}: so a
translator sees only the words, and a new release or link does not make
the translations of a block stale.
"""

import hashlib
import html
import json
import re
import sys
from html.parser import HTMLParser
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "site"
CATALOGS = SITE / "i18n"
APP_I18N = ROOT / "i18n"
PAGES = ["index.html", "guide.html", "specs.html", "support.html"]
ORIGIN = "https://triib.run"
# Languages that read right to left.
RIGHT_TO_LEFT = {"ar", "fa", "he", "ur"}
# A language that holds only what it spells differently, and takes the
# rest from US English, as the app's own en-GB does.
SPELLING_ONLY = {"en-GB"}

# Elements whose content is one block of text to translate, unless one
# holds another; links and spans count only outside them.
BLOCKS = {
    "title", "h1", "h2", "h3", "h4", "p", "li", "td", "th", "dt", "dd",
    "figcaption", "summary", "caption", "label", "button", "option",
}
INLINE = {"a", "span"}
VOID = {
    "area", "base", "br", "col", "embed", "hr", "img", "input", "link",
    "meta", "source", "track", "wbr",
}
# Code samples stay as they are.
SKIP = {"script", "style", "pre"}
ATTRIBUTES = {"alt", "title", "aria-label", "placeholder"}
# Not \b, which an underscore defeats, as in triib_1.0.0-1_amd64.deb.
VERSION = re.compile(r"(?<![\d.])\d+\.\d+\.\d+(?![\d.])")
# Extra text the build adds to the pages, not in the English source.
EXTRAS = {
    "extra:policy-note": "This translation is given for convenience; the "
    "English version of this policy is the one that applies.",
    "extra:shot-note": "This screenshot is in English. triib is also "
    "available in many other languages.",
}


def key_of(text):
    return hashlib.sha1(text.encode()).hexdigest()[:12]


START_TAG = re.compile(r"<([a-zA-Z][a-zA-Z0-9]*)(\s[^<>]*?)?(/?)>|</([a-zA-Z][a-zA-Z0-9]*)>")


def template(source):
    """The text of a block as the catalog keeps it, on one line with its
    tags' attributes and release numbers left out, and what puts them
    back: the tags by their short names, and the numbers in order."""
    tags = {}
    counts = {}
    open_names = []

    def shorten(match):
        name, attributes, void, closing = match.groups()
        if closing:
            # The short name of the open tag it closes, if it had one.
            for index in range(len(open_names) - 1, -1, -1):
                if open_names[index][0] == closing:
                    short = open_names.pop(index)[1]
                    return f"</{short}>" if short else match.group(0)
            return match.group(0)
        if not attributes or not attributes.strip():
            if name not in VOID and not void:
                open_names.append((name, None))
            return match.group(0)
        counts[name] = counts.get(name, 0) + 1
        short = f"{name}{counts[name]}"
        tags[short] = match.group(0)
        if name not in VOID and not void:
            open_names.append((name, short))
        return f"<{short}>"

    flat = " ".join(source.split())
    text = START_TAG.sub(shorten, flat)
    numbers = VERSION.findall(text)
    return VERSION.sub("{v}", text), tags, numbers


def normalized(source):
    return template(source)[0]


def restored(translated, source):
    """A block's translation with the English block's tags and numbers
    put back."""
    _, tags, numbers = template(source)
    numbers = iter(numbers)

    def put_back(match):
        closing, short = match.group(1), match.group(2)
        if short not in tags:
            return match.group(0)
        if closing:
            return f"</{re.match(r'[a-zA-Z]+', short).group(0)}>"
        return tags[short]

    text = re.sub(r"<(/?)([a-zA-Z]+\d+)>", put_back, translated)
    return re.sub(r"\{v\}", lambda _: next(numbers, "{v}"), text)


def has_words(source):
    text = html.unescape(re.sub(r"<[^>]+>", " ", source))
    return re.search(r"[^\W\d_]", text) is not None


class Segments(HTMLParser):
    """Finds the blocks and attributes of a page, by where they are in
    its source, and text outside any block, which would stay English."""

    def __init__(self, source):
        super().__init__(convert_charrefs=False)
        self.source = source
        self.lines = [0]
        for line in source.splitlines(keepends=True):
            self.lines.append(self.lines[-1] + len(line))
        # (tag, where its content starts, whether it is a block, whether
        # it holds one)
        self.stack = []
        self.blocks = []  # (start, end, source)
        self.attributes = []  # (start, end, value)
        self.stray = []
        self.skipping = 0

    def position(self):
        line, column = self.getpos()
        return self.lines[line - 1] + column

    def in_block(self):
        return any(entry[2] for entry in self.stack)

    def handle_starttag(self, tag, attrs):
        start = self.position()
        text = self.get_starttag_text()
        self.attribute_spans(start, text, tag, attrs)
        if tag in VOID:
            return
        if tag in SKIP:
            self.skipping += 1
        block = tag in BLOCKS or (tag in INLINE and not self.in_block())
        if block:
            for entry in self.stack:
                if entry[2]:
                    entry[3] = True
        self.stack.append([tag, start + len(text), block, False])

    def handle_startendtag(self, tag, attrs):
        self.attribute_spans(self.position(), self.get_starttag_text(), tag, attrs)

    def attribute_spans(self, start, text, tag, attrs):
        names = set(ATTRIBUTES)
        if tag == "meta" and dict(attrs).get("name") == "description":
            names.add("content")
        for name, value in attrs:
            if name not in names or not value or not has_words(value):
                continue
            found = re.search(
                r'\s%s\s*=\s*"([^"]*)"' % re.escape(name), text
            )
            if found:
                self.attributes.append(
                    (start + found.start(1), start + found.end(1), found.group(1))
                )

    def handle_endtag(self, tag):
        if tag in VOID:
            return
        end = self.position()
        while self.stack:
            open_tag, inner, block, holds = self.stack.pop()
            if open_tag in SKIP:
                self.skipping -= 1
            if block and not holds and open_tag == tag:
                content = self.source[inner:end]
                if has_words(content):
                    self.blocks.append((inner, end, content))
            if open_tag == tag:
                return

    def handle_data(self, data):
        if self.skipping or self.in_block() or not data.strip():
            return
        if has_words(data):
            self.stray.append(" ".join(data.split()))


def segments(page):
    source = (SITE / page).read_text()
    parser = Segments(source)
    parser.feed(source)
    parser.close()
    return source, parser


def catalog():
    """Every text of every page, in order, keyed by its hash."""
    texts = {}
    for page in PAGES:
        _, found = segments(page)
        if found.stray:
            sys.exit(f"{page}: text outside any block: {found.stray[:3]}")
        for _, _, content in found.blocks:
            text = normalized(content)
            texts.setdefault(key_of(text), {"page": page, "text": text})
        for _, _, value in found.attributes:
            text = normalized(value)
            texts.setdefault(key_of(text), {"page": page, "text": text, "attribute": True})
    for key, text in EXTRAS.items():
        texts[key] = {"page": "index.html", "text": text}
    return texts


def languages():
    """The app's languages, with their names in themselves."""
    found = {}
    for folder in sorted(APP_I18N.iterdir()):
        ftl = folder / "triib.ftl"
        if not ftl.is_file():
            continue
        values = dict(
            re.findall(
                r"^(language-name|settings-language|common-close) = (.*)$", ftl.read_text(), re.M
            )
        )
        found[folder.name] = values
    english = found["en"]
    for values in found.values():
        values.setdefault("settings-language", english["settings-language"])
        values.setdefault("common-close", english["common-close"])
    # The site's English is the app's US English, named plainly.
    found["en"]["language-name"] = "English"
    return found


def translations(language):
    path = CATALOGS / f"{language}.json"
    return json.loads(path.read_text()) if path.is_file() else {}


TAG = re.compile(r"</?([a-zA-Z][a-zA-Z0-9]*)")


def problems(language, source_texts):
    """What LANG's catalog lacks or breaks: missing texts, texts the
    English no longer has, and inline markup or {v} that does not match."""
    found = translations(language)
    said = []
    for key, entry in source_texts.items():
        if key not in found:
            if language not in SPELLING_ONLY:
                said.append(f"missing {key}: {entry['text'][:60]}")
            continue
        translated = found[key]
        if sorted(TAG.findall(translated)) != sorted(TAG.findall(entry["text"])):
            said.append(f"markup differs in {key}: {translated[:60]}")
        if translated.count("{v}") != entry["text"].count("{v}"):
            said.append(f"{{v}} differs in {key}")
        for code in re.findall(r"<code>(.*?)</code>", entry["text"]):
            if f"<code>{code}</code>" not in translated and code.isascii():
                said.append(f"<code>{code}</code> changed in {key}")
    for key in found:
        if key not in source_texts:
            said.append(f"no longer in the English: {key}")
    return said


def asset(url):
    """Whether a relative URL is a file beside the pages, which a page one
    folder down reaches with ../, rather than another page."""
    if re.match(r"^([a-z]+:|#|/)", url):
        return False
    path = url.split("#")[0]
    return path not in ("", "./") and not path.endswith(".html")


def language_menu(page, current, names):
    label = html.escape(names[current]["settings-language"])
    items = []
    for code, values in names.items():
        href = page_url(code, page, relative_from=current)
        name = html.escape(values["language-name"])
        here = ' aria-current="page"' if code == current else ""
        items.append(f'<li><a href="{href}" hreflang="{code}" lang="{code}"{here}>{name}</a></li>')
    globe = (
        '<svg viewBox="0 0 24 24" width="20" height="20" aria-hidden="true">'
        '<path fill="currentColor" d="M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm6.9 6h-2.9a15.7 '
        "15.7 0 0 0-1.4-3.6A8 8 0 0 1 18.9 8ZM12 4c.8 1.2 1.5 2.5 1.9 4h-3.8c.4-1.5 1.1-2.8 "
        "1.9-4ZM4.3 14a8.2 8.2 0 0 1 0-4h3.4a16.5 16.5 0 0 0 0 4H4.3Zm.8 2h3a15.7 15.7 0 0 0 1.3 "
        "3.6A8 8 0 0 1 5.1 16Zm3-8h-3a8 8 0 0 1 4.3-3.6A15.7 15.7 0 0 0 8.1 8ZM12 20c-.8-1.2-1.5-"
        "2.5-1.9-4h3.8c-.4 1.5-1.1 2.8-1.9 4Zm2.3-6H9.7a14.7 14.7 0 0 1 0-4h4.6a14.7 14.7 0 0 1 0 "
        "4Zm.3 5.6c.6-1.1 1-2.3 1.3-3.6h3a8 8 0 0 1-4.3 3.6Zm1.7-5.6a16.5 16.5 0 0 0 0-4h3.4a8.2 "
        '8.2 0 0 1 0 4h-3.4Z"/></svg>'
    )
    return (
        f'<details class="languages"><summary aria-label="{label}">{globe}'
        f'<span>{html.escape(names[current]["language-name"])}</span></summary>'
        f'<ul>{"".join(items)}</ul></details>'
        # Closes the menu on a click or Escape elsewhere, as a menu does.
        "<script>(function () { var menu = document.currentScript.previousElementSibling;"
        ' document.addEventListener("click", function (event) {'
        " if (!menu.contains(event.target)) menu.open = false; });"
        ' document.addEventListener("keydown", function (event) {'
        ' if (event.key === "Escape") menu.open = false; }); })();</script>'
    )


def viewer(close):
    """The dialog a screenshot opens in at its own size, which a click or Escape closes."""
    label = html.escape(close, quote=True)
    return (
        '<dialog class="viewer"><div class="viewer-frame"></div>'
        f'<button type="button" class="viewer-close" aria-label="{label}">'
        '<svg viewBox="0 0 24 24" width="24" height="24" aria-hidden="true">'
        '<path fill="currentColor" d="M19 6.4 17.6 5 12 10.6 6.4 5 5 6.4 10.6 12 5 17.6 6.4 19 '
        '12 13.4 17.6 19 19 17.6 13.4 12z"/></svg></button></dialog>'
        "<script>(function () { var viewer = document.currentScript.previousElementSibling;"
        ' var frame = viewer.querySelector(".viewer-frame");'
        ' document.querySelectorAll("a.shot-link").forEach(function (link) {'
        ' link.addEventListener("click", function (event) {'
        " if (event.button || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;"
        " event.preventDefault();"
        ' var shot = link.querySelector("img"), picture = document.createElement("img");'
        ' picture.src = link.href; picture.alt = shot.alt;'
        ' picture.setAttribute("width", shot.getAttribute("width"));'
        ' picture.setAttribute("height", shot.getAttribute("height"));'
        " frame.replaceChildren(picture); viewer.showModal(); }); });"
        ' viewer.addEventListener("click", function () { viewer.close(); });'
        ' viewer.addEventListener("close", function () { frame.replaceChildren(); }); })();</script>'
    )


def page_url(language, page, relative_from=None):
    """Where PAGE in LANGUAGE is: absolute, or from a page in another."""
    folder = "" if language == "en" else f"{language}/"
    name = "" if page == "index.html" else page
    if relative_from is None:
        return f"{ORIGIN}/{folder}{name}"
    up = "" if relative_from == "en" else "../"
    return f"{up}{folder}{name}" or "./"


# On an English page reached from another site, a reader whose browser
# prefers one of the site's languages is taken to that one. A reader
# who chose English in the menu came from the site itself, so stays.
REDIRECT = """<script>
(function () {
  var languages = %s;
  try {
    if (document.referrer && new URL(document.referrer).host === location.host) return;
  } catch (e) {}
  var wanted = navigator.languages || [navigator.language || ""];
  for (var i = 0; i < wanted.length; i++) {
    var tag = wanted[i].toLowerCase();
    var match = languages[tag] || languages[tag.split("-")[0]];
    // English other than British stays here.
    if (!match && tag.split("-")[0] === "en") return;
    if (match) {
      location.replace(match + "/" + location.pathname.split("/").pop() + location.hash);
      return;
    }
  }
})();
</script>"""


def redirect_script(names):
    table = {}
    for code in names:
        if code == "en":
            continue
        table[code.lower()] = code
        base = code.split("-")[0].lower()
        # A bare language goes to its first variant: pt to pt-BR, zh to
        # zh-CN; bare English is the site's own.
        if base != "en":
            table.setdefault(base, code)
    # English spelled as in Britain.
    for region in ("au", "nz", "ie", "za", "in"):
        table[f"en-{region}"] = "en-GB"
    table["zh-hk"] = table["zh-mo"] = table.get("zh-tw", "zh-TW")
    table["zh-hant"] = "zh-TW"
    table["zh-hans"] = "zh-CN"
    # Norwegian as browsers also name it.
    table["no"] = table["nn"] = "nb"
    return REDIRECT % json.dumps(table, sort_keys=True)


# The download table's rows, by the files that fill them in: each pattern
# takes the release number, and names the processor.
RELEASE_FILES = {
    "msi": r"triib-{v}-(?P<arch>[^-]+)\.msi",
    "zip": r"triib-{v}-(?P<arch>[^-]+)-windows\.zip",
    "pkg": r"triib-{v}-(?P<arch>[^-]+)\.pkg",
    "debian": r"triib-{v}-debian-(?P<arch>[^.-]+)\.tar\.gz",
    "fedora": r"triib-{v}-fedora-(?P<arch>[^.-]+)\.tar\.gz",
    "archtar": r"triib-{v}-arch-(?P<arch>[^.-]+)\.tar\.gz",
    "deb": r"triib_{v}-\d+_(?P<arch>[^.]+)\.deb",
    "rpm": r"triib-{v}-\d+\.(?P<arch>[^.]+)\.rpm",
    "pacman": r"triib-{v}-\d+-(?P<arch>[^.-]+)\.pkg\.tar\.zst",
    "tar": r"triib-{v}-(?P<arch>[^-]+)-linux\.tar\.gz",
}
# What each processor is called, and in what order, in a row; a Mac's
# by its kind of chip.
PROCESSORS = {
    "x64": "x64", "x86_64": "x86_64", "amd64": "x86_64",
    "arm64": "ARM64", "aarch64": "ARM64", "riscv64": "RISC-V",
}
PROCESSOR_ORDER = ["x64", "x86_64", "amd64", "arm64", "aarch64", "riscv64"]
MAC_PROCESSORS = {"arm64": "Apple Silicon", "x86_64": "Intel"}
MAC_ORDER = ["arm64", "x86_64"]
# The Arch port that runs on each processor the PKGBUILD names.
ARCH_PORTS = {"x86_64": "Arch Linux", "aarch64": "Arch Linux ARM",
              "riscv64": "Arch Linux RISC-V"}


def page_version():
    """The release number the English pages show, which the build
    replaces with the latest release's."""
    numbers = set()
    for page in PAGES:
        _, found = segments(page)
        for _, _, content in found.blocks:
            numbers.update(template(content)[2])
    if len(numbers) != 1:
        sys.exit(f"the pages should show one release number, not {sorted(numbers)}")
    return numbers.pop()


def pkgbuild_processors(pkgbuild):
    """The processors the Arch row names, from the PKGBUILD's arch=(),
    each with the Arch port that runs on it."""
    found = re.search(r"^arch=\(([^)]*)\)", pkgbuild, re.M)
    if not found:
        sys.exit("the release's PKGBUILD names no arch=()")
    names = re.findall(r"[\w-]+", found.group(1))
    unknown = [name for name in names if name not in ARCH_PORTS]
    if unknown or not names:
        sys.exit(f"no Arch port is named for {unknown or 'no processor'}")
    names.sort(key=PROCESSOR_ORDER.index)
    return " · ".join(f"{PROCESSORS[name]} ({ARCH_PORTS[name]})" for name in names)


def fill_release(out, release, pkgbuild, shown):
    """A built page with its download table filled in from the release
    and its PKGBUILD, and the release number SHOWN in its text made the
    release's."""
    version = release["tag_name"].removeprefix("v")
    files = {asset["name"]: asset["browser_download_url"] for asset in release["assets"]}

    def links(kind):
        pattern = re.compile(RELEASE_FILES[kind].replace("{v}", re.escape(version)))
        found = [(match["arch"], files[name]) for name in files if (match := pattern.fullmatch(name))]
        names, order = (MAC_PROCESSORS, MAC_ORDER) if kind == "pkg" else (PROCESSORS, PROCESSOR_ORDER)
        found.sort(key=lambda entry: (order.index(entry[0]) if entry[0] in order else len(order), entry[0]))
        return " · ".join(f'<a href="{url}">{names.get(arch, arch)}</a>' for arch, url in found)

    def row(match):
        kind, body = match.group(1), match.group(2)
        if kind == "arch":
            if "PKGBUILD" not in files:
                return ""
            return "<tr>" + body.replace(
                "<span data-release-links></span>", pkgbuild_processors(pkgbuild)
            ) + "</tr>"
        if kind not in RELEASE_FILES:
            sys.exit(f"no files fill in a {kind} row")
        filled = links(kind)
        if not filled:
            return ""
        return "<tr>" + body.replace("<span data-release-links></span>", filled) + "</tr>"

    def by_release(match):
        """Kept until, or since, the release that has files of the kind named."""
        tag, before, when, kind, after, body = match.groups()
        return f"<{tag}{before}{after}>{body}</{tag}>" if bool(links(kind)) == (when == "since") else ""

    out = re.sub(r'<(tr|p)([^>]*) data-(until|since)="([a-z]+)"([^>]*)>(.*?)</\1>', by_release, out, flags=re.S)
    out = re.sub(r'<tr data-release="([a-z]+)">(.*?)</tr>', row, out, flags=re.S)

    def asset_link(match):
        name = match.group(1)
        if name not in files:
            sys.exit(f"the latest release, {release['tag_name']}, has no {name}")
        return f'href="{files[name]}"'

    out = re.sub(r'href="[^"]*" data-asset="([^"]+)"', asset_link, out)
    # The release number in the text, not in links or attributes.
    return re.sub(
        r">([^<]*)<",
        lambda m: ">"
        + VERSION.sub(lambda n: version if n.group(0) == shown else n.group(0), m.group(1))
        + "<",
        out,
    )


def build_page(page, language, names, source_texts):
    source, found = segments(page)
    found_translations = {} if language == "en" else translations(language)
    replacements = []
    for start, end, content in found.blocks + found.attributes:
        text = normalized(content)
        translated = found_translations.get(key_of(text))
        if translated is not None:
            replacement = restored(translated, content)
            if (start, end) in {(a, b) for a, b, _ in found.attributes}:
                replacement = html.escape(html.unescape(replacement), quote=True)
            replacements.append((start, end, replacement))
    out = source
    for start, end, replacement in sorted(replacements, reverse=True):
        out = out[:start] + replacement + out[end:]

    shot_note = html.escape(
        found_translations.get("extra:shot-note", EXTRAS["extra:shot-note"]), quote=False
    )
    out = re.sub(
        r'(<img class="shot[^"]*" src="([^"]+)"[^>]*>)',
        lambda match: f'<a class="shot-link" href="{match.group(2)}">{match.group(1)}'
        f'<span class="shot-note" aria-hidden="true">{shot_note}</span></a>',
        out,
    )
    out = out.replace("</body>", viewer(names[language]["common-close"]) + "\n</body>", 1)

    direction = ' dir="rtl"' if language in RIGHT_TO_LEFT else ""
    out = out.replace('<html lang="en">', f'<html lang="{language}"{direction}>', 1)
    if language != "en":
        out = re.sub(
            r'(\s(?:src|href)=")([^"]+)"',
            lambda m: f'{m.group(1)}../{m.group(2)}"' if asset(m.group(2)) else m.group(0),
            out,
        )
        # Each of a srcset's images, before its density.
        out = re.sub(
            r'(\ssrcset=")([^"]+)"',
            lambda m: m.group(1)
            + ", ".join(
                f"../{item}" if asset(item.split()[0]) else item
                for item in map(str.strip, m.group(2).split(","))
            )
            + '"',
            out,
        )
    alternates = "".join(
        f'<link rel="alternate" hreflang="{code}" href="{page_url(code, page)}">\n'
        for code in names
    )
    alternates += f'<link rel="alternate" hreflang="x-default" href="{page_url("en", page)}">\n'
    head_extra = alternates + (redirect_script(names) + "\n" if language == "en" else "")
    out = out.replace("</head>", head_extra + "</head>", 1)
    out = re.sub(
        r"(<header class=\"top\">.*?)(\s*</nav>)",
        lambda m: m.group(1) + "\n    " + language_menu(page, language, names) + m.group(2),
        out,
        count=1,
        flags=re.S,
    )
    note = found_translations.get("extra:policy-note")
    if note and page == "index.html":
        out = re.sub(
            r'(<section id="code-signing" class="policy">\s*<h2>.*?</h2>)',
            lambda m: m.group(1) + f'\n    <p class="small">{note}</p>',
            out,
            count=1,
            flags=re.S,
        )
    return out


def main(argv):
    command = argv[1] if len(argv) > 1 else ""
    if command == "extract":
        CATALOGS.mkdir(exist_ok=True)
        texts = catalog()
        (CATALOGS / "en.json").write_text(
            json.dumps(texts, ensure_ascii=False, indent=1) + "\n"
        )
        print(f"{len(texts)} texts in site/i18n/en.json")
    elif command == "check":
        texts = catalog()
        wanted = argv[2:] or [code for code in languages() if code != "en"]
        failed = False
        for language in wanted:
            said = problems(language, texts)
            if said:
                failed = True
                print(f"{language}: {len(said)} problems")
                for line in said[:20]:
                    print(f"  {line}")
            else:
                print(f"{language}: ok")
        sys.exit(1 if failed else 0)
    elif command == "build" and len(argv) == 5:
        out = Path(argv[2])
        release = json.loads(Path(argv[3]).read_text())
        pkgbuild = Path(argv[4]).read_text()
        shown = page_version()
        names = languages()
        texts = catalog()
        for language in names:
            folder = out if language == "en" else out / language
            folder.mkdir(parents=True, exist_ok=True)
            for page in PAGES:
                built = build_page(page, language, names, texts)
                (folder / page).write_text(fill_release(built, release, pkgbuild, shown))
        print(f"Built {len(PAGES)} pages in {len(names)} languages, for {release['tag_name']}")
    else:
        sys.exit(__doc__)


if __name__ == "__main__":
    main(sys.argv)
