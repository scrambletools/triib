#!/usr/bin/env python3
"""Writes docs/THIRD-PARTY.md and the license notices the packages carry, or with --check fails when they are out of date."""

import html
import json
import re
import subprocess
import sys
import textwrap
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "docs" / "THIRD-PARTY.md"
NOTICES = ROOT / "packaging" / "third-party" / "THIRD-PARTY-LICENSES.txt"
TEXTS = ROOT / "packaging" / "third-party" / "texts"

BUNDLED = [
    ("FFmpeg", "LGPL-2.1-or-later", "decodes the video preview, as shared libraries; carried in the .deb, .rpm, ready-made Arch package, Linux archives and triib.run's macOS app, the system's when built from a PKGBUILD, and absent on Windows and in the App Store edition", "https://ffmpeg.org"),
    ("KDE's blur protocol", "LGPL-2.1-or-later", "a description of window blur, compiled in on Linux by wayland-protocols-plasma for winit", "https://invent.kde.org/libraries/plasma-wayland-protocols"),
    ("avb-endpointd, gptpd", "MIT OR Apache-2.0", "separate programs by Scramble Tools, in packages of their own beside triib's in the Linux downloads, and in the tarball", "https://github.com/scrambletools"),
    ("Npcap", "proprietary", "raw Ethernet on Windows; never shipped, installed by the user and loaded when triib runs", "https://npcap.com"),
    ("Roboto Flex", "OFL-1.1", "interface font, from scramble-ui", "https://github.com/googlefonts/roboto-flex"),
    ("Material Symbols Rounded", "Apache-2.0", "icons, from scramble-ui", "https://github.com/google/material-design-icons"),
    ("Cantarell", "OFL-1.1", "font of the window titles sctk-adwaita draws, on Linux", "https://cantarell.gnome.org"),
    ("Rust's standard library", "MIT OR Apache-2.0", "compiled into every program", "https://github.com/rust-lang/rust"),
    ("iced_graphics, iced_wgpu, iced_widget, iced_winit, smithay-clipboard", "MIT", "with patches, from scramble-ui's vendor/", "https://github.com/iced-rs/iced"),
    ("winit", "Apache-2.0", "with patches, from scramble-ui's vendor/", "https://github.com/rust-windowing/winit"),
]

PROGRAMS = {"triib", "triib-cli", "triib-netraw"}

TARGETS = [
    "x86_64-unknown-linux-gnu",
    "aarch64-unknown-linux-gnu",
    "riscv64gc-unknown-linux-gnu",
    "x86_64-pc-windows-msvc",
    "aarch64-pc-windows-msvc",
    "x86_64-apple-darwin",
    "aarch64-apple-darwin",
]

# Texts for crates published without their own, by repository.
UPSTREAM = {
    "AccessKit/accesskit": ["accesskit-MIT", "Apache-2.0", "accesskit-chromium"],
    "rusticata/asn1-rs": ["asn1-rs"],
    "DoumanAsh/clipboard-win": ["clipboard-win"],
    "SSheldon/malloc_buf": ["sheldon-MIT"],
    "SSheldon/rust-block": ["sheldon-MIT"],
    "SSheldon/rust-dispatch": ["sheldon-MIT"],
    "aclysma/profiling": ["profiling"],
    "brendanzab/gl-rs": ["khronos"],
    "dignifiedquire/sonora": ["sonora"],
    "gfx-rs/rspirv": ["Apache-2.0"],
    "iced-rs/iced": ["iced"],
    "lifthrasiir/hexf": ["hexf"],
    "madsmtm/objc2": ["objc2-MIT", "objc2-Zlib", "sheldon-MIT"],
    "nical/lyon": ["lyon"],
    "nical/rust_debug": ["svg_fmt"],
    "projectfluent/fluent-langneg-rs": ["fluent-langneg"],
    "ralfbiedert/openh264-rs": ["openh264-rs"],
    "rust-bakery/cookie-factory": ["cookie-factory"],
    "rustaudio/sample": ["dasp"],
    "scrambletools/Linux-AVB-Endpoint": ["avb-endpointd"],
    "scrambletools/scramble-media": ["scramble-ui"],
    "scrambletools/scramble-ui": ["scramble-ui"],
    "zakarumych/gpu-alloc": ["gpu-alloc"],
    "zakarumych/gpu-descriptor": ["gpu-descriptor"],
    "zbraniecki/pluralrules": ["Apache-2.0"],
    "zmwangx/rust-ffmpeg-sys": ["ffmpeg-sys"],
}

# Parts inside crates whose texts the crates leave out.
INSIDE = {
    "aws-lc-sys": ["jitterentropy", "s2n-bignum"],
    "sctk-adwaita": ["cantarell"],
}

LICENSE_FILE = re.compile(r"(licen[cs]e|copying|copyright|notice|unlicense|ofl|patents)", re.IGNORECASE)
NOT_SHIPPED = {"tests", "examples", "scripts", "benches"}


def dependencies(targets=()):
    command = ["cargo", "metadata", "--format-version", "1", "--locked", "--all-features"]
    for target in targets:
        command += ["--filter-platform", target]
    metadata = json.loads(subprocess.check_output(command, cwd=ROOT))
    own = set(metadata["workspace_members"])
    packages = {package["id"]: package for package in metadata["packages"]}
    nodes = {node["id"]: node for node in metadata["resolve"]["nodes"]}
    stack = [member for member in own if packages[member]["name"] in PROGRAMS]
    seen = set()
    while stack:
        package = stack.pop()
        if package in seen:
            continue
        seen.add(package)
        for dependency in nodes[package]["deps"]:
            if any(kind["kind"] in (None, "build") for kind in dependency["dep_kinds"]):
                stack.append(dependency["pkg"])
    return sorted(
        (packages[package] for package in seen - own),
        key=lambda package: (package["name"], package["version"]),
    )


def document():
    crates = dependencies()
    by_license = defaultdict(list)
    for package in crates:
        by_license[package["license"] or "see the crate"].append(f"{package['name']} {package['version']}")
    lines = [
        "# Third-party components",
        "",
        "triib is licensed under the GNU General Public License, version 3 or",
        "later (see LICENSE), and under a commercial license (see COMMERCIAL.md).",
        "It is built from the components below, each under its own license. This",
        "file is generated by `scripts/third-party.py`.",
        "",
        "## Bundled and system parts",
        "",
        "| Component | License | Use |",
        "|---|---|---|",
    ]
    lines += [f"| [{name}]({url}) | {license} | {use} |" for name, license, use, url in BUNDLED]
    lines += ["", f"## Rust crates ({len(crates)})", "", "Grouped by license, as each crate declares it, for every system.", ""]
    for license in sorted(by_license, key=lambda license: (-len(by_license[license]), license)):
        lines += [f"### {license}", "", ", ".join(by_license[license]), ""]
    return "\n".join(lines)


def license_texts(package):
    folder = Path(package["manifest_path"]).parent
    found = []
    for path in sorted(folder.rglob("*")):
        inside = path.relative_to(folder)
        if not path.is_file() or path.suffix == ".rs" or NOT_SHIPPED & set(inside.parts):
            continue
        if LICENSE_FILE.match(path.name):
            found.append(path.read_text(encoding="utf-8", errors="replace"))
        elif path.suffix == ".xml" and package["name"].startswith("wayland-"):
            xml = path.read_text(encoding="utf-8")
            for notice in re.findall(r"<copyright>(.*?)</copyright>", xml, re.DOTALL):
                data = re.fullmatch(r"\s*<!\[CDATA\[(.*)\]\]>\s*", notice, re.DOTALL)
                found.append(data[1] if data else html.unescape(notice))
    if not found:
        repository = (package["repository"] or "").removesuffix(".git").split("github.com/")[-1].strip("/")
        if repository not in UPSTREAM:
            sys.exit(f"{package['name']} {package['version']} has no license text: add one to {TEXTS.relative_to(ROOT)}")
        found = [text_of(name) for name in UPSTREAM[repository]]
    return found + [text_of(name) for name in INSIDE.get(package["name"], [])]


def text_of(name):
    return (TEXTS / f"{name}.txt").read_text(encoding="utf-8")


def tidy(text):
    lines = [line.rstrip() for line in text.replace("\f", "\n").splitlines()]
    while lines and not lines[0]:
        lines.pop(0)
    margin = min((len(line) - len(line.lstrip()) for line in lines if line), default=0)
    return "\n".join(line[margin:] for line in lines).rstrip()


def notices():
    crates = dependencies(TARGETS)
    texts = {}
    std = "Rust's standard library"
    for user, found in [(std, [text_of("rust-std"), text_of("compiler-builtins")])] + [
        (f"{package['name']} {package['version']}", license_texts(package)) for package in crates
    ]:
        for text in map(tidy, found):
            if text:
                users = texts.setdefault(" ".join(text.split()), (text, []))[1]
                if user not in users:
                    users.append(user)
    rule = "=" * 78
    lines = [
        "Third-party licenses",
        "",
        "triib includes the parts below, each under its own license. One list serves",
        "every system, so a part named here may not be in this copy of triib. Where",
        "triib carries FFmpeg, FFmpeg's licenses are in a folder of their own.",
        "",
        "Each part and the license it declares:",
        "",
        f"  {std}: MIT OR Apache-2.0",
    ]
    lines += [f"  {package['name']} {package['version']}: {package['license'] or 'see its text'}" for package in crates]
    for text, users in texts.values():
        lines += ["", rule, *textwrap.wrap(", ".join(users), 78), rule, "", text]
    return "\n".join(lines) + "\n"


def main():
    outputs = {OUTPUT: document(), NOTICES: notices()}
    if "--check" in sys.argv[1:]:
        for path, text in outputs.items():
            if not path.exists() or path.read_text(encoding="utf-8") != text:
                sys.exit(f"{path.relative_to(ROOT)} is out of date: run python3 scripts/third-party.py")
        return
    for path, text in outputs.items():
        path.write_text(text, encoding="utf-8")


if __name__ == "__main__":
    main()
