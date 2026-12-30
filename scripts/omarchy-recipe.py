#!/usr/bin/env python3
"""Puts an app's recipe into a checkout of omarchy-pkgs, and links the pull request with it."""

import argparse
import difflib
import json
import re
import sys
import urllib.parse
from pathlib import Path

UPSTREAM = "omacom/omarchy-pkgs"
BRANCH = "master"
ARCHES = ("x86_64", "aarch64")
TAGS = r"v(?P<version>[0-9]+(?:\.[0-9]+)*)"


def field(recipe, name):
    found = re.search(rf"^{name}=(.*)$", recipe, re.M)
    return found.group(1).strip("'\"") if found else None


def number(version):
    if not re.fullmatch(r"\d+(\.\d+)*", version or ""):
        sys.exit(f"not a released version: {version}")
    return tuple(int(part) for part in version.split("."))


def for_omarchy(recipe):
    found = re.search(r"^arch=\(([^)]*)\)", recipe, re.M)
    if not found:
        sys.exit("the PKGBUILD has no arch=()")
    has = re.findall(r"[\w-]+", found.group(1))
    if has != ["any"]:
        has = [arch for arch in ARCHES if arch in has]
        if not has:
            sys.exit("the PKGBUILD is for none of Omarchy's architectures")
    line = "arch=(" + " ".join(f"'{arch}'" for arch in has) + ")"
    return recipe[: found.start()] + line + recipe[found.end() :]


def files(directory):
    recipe = (directory / "PKGBUILD").read_text()
    if re.search(r"^\s*(\w+sums(_\w+)?=\()?\s*'SKIP'", recipe, re.M):
        sys.exit("the PKGBUILD leaves a checksum out: use the one of a release")
    result = {"PKGBUILD": for_omarchy(recipe)}
    install = field(recipe, "install")
    if install:
        result[install] = (directory / install).read_text()
    return result


def without_version(text):
    text = re.sub(r"^(pkgver|pkgrel)=.*\n", "", text, flags=re.M)
    return re.sub(r"\b[0-9a-f]{64}\b", "", text)


def same_recipe(new, target):
    return all(
        (target / name).exists() and without_version((target / name).read_text()) == without_version(text)
        for name, text in new.items())


def current(package, pkgs):
    path = pkgs / "pkgbuilds" / package / "PKGBUILD"
    return field(path.read_text(), "pkgver") if path.exists() else None


def warn_changes(previous, target):
    for name, text in files(previous).items():
        path = target / name
        theirs = path.read_text() if path.exists() else ""
        theirs = re.sub(r"^pkgrel=.*$", f"pkgrel={field(text, 'pkgrel')}", theirs, flags=re.M)
        diff = list(difflib.unified_diff(
            text.splitlines(), theirs.splitlines(), f"released/{name}", f"omarchy/{name}", lineterm=""))
        if diff:
            print(f"::warning::Omarchy changed {name} since the version they have was "
                  "released. The new recipe undoes that: carry it over first where it matters.",
                  file=sys.stderr)
            print("\n".join(diff), file=sys.stderr)


def add(args):
    target = args.pkgs / "pkgbuilds" / args.package
    new = files(args.recipe)
    if field(new["PKGBUILD"], "pkgname") != args.package:
        sys.exit(f"the PKGBUILD is not {args.package}'s")
    version = field(new["PKGBUILD"], "pkgver")
    has = current(args.package, args.pkgs)
    kind = "new"
    if has:
        if number(has) > number(version):
            sys.exit(f"Omarchy has {args.package} {has}, which is later than {version}")
        if same_recipe(new, target):
            sys.exit("the recipe has not changed, and Omarchy's bot brings new versions by itself")
        kind = "recipe"
        if args.previous:
            warn_changes(args.previous, target)
        if has == version:
            theirs = field((target / "PKGBUILD").read_text(), "pkgrel")
            new["PKGBUILD"] = re.sub(
                r"^pkgrel=.*$", f"pkgrel={int(theirs.split('.')[0]) + 1}", new["PKGBUILD"], flags=re.M)
    (target / ".omarchy").mkdir(parents=True, exist_ok=True)
    for name, text in new.items():
        (target / name).write_text(text)
    metadata = target / ".omarchy" / "package.json"
    if not metadata.exists():
        project = field(new["PKGBUILD"], "url").removeprefix("https://github.com/")
        values = {"source": "local"}
        if args.rebuild_on:
            values["rebuild_on"] = args.rebuild_on
        values["upstream"] = {"watch": {"github": project, "pattern": TAGS}}
        metadata.write_text(json.dumps(values, indent=2) + "\n")
    else:
        values = json.loads(metadata.read_text())
        if values.get("sync") is False or "watch" not in values.get("upstream", {}):
            print("::warning::Omarchy's package.json keeps its bot from following releases", file=sys.stderr)
    print(kind)


def link(args):
    parts = [args.about.read_text().strip() if args.about else args.change]
    if args.tested:
        parts.append(args.tested)
    query = urllib.parse.urlencode(
        {"expand": "1", "title": args.title, "body": "\n\n".join(parts)}, quote_via=urllib.parse.quote)
    print(f"https://github.com/{UPSTREAM}/compare/{BRANCH}...{args.head}?{query}")


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    commands = parser.add_subparsers(dest="command", required=True)
    for name, run in (("add", add), ("current", None), ("link", link)):
        command = commands.add_parser(name)
        command.set_defaults(run=run)
        if name != "link":
            command.add_argument("--package", required=True)
            command.add_argument("--pkgs", type=Path, required=True)
        if name == "add":
            command.add_argument("--recipe", type=Path, required=True)
            command.add_argument("--previous", type=Path)
            command.add_argument("--rebuild-on", nargs="+")
        if name == "link":
            text = command.add_mutually_exclusive_group(required=True)
            text.add_argument("--about", type=Path)
            text.add_argument("--change")
            command.add_argument("--title", required=True)
            command.add_argument("--head", required=True)
            command.add_argument("--tested")
    args = parser.parse_args()
    if args.run:
        args.run(args)
    else:
        print(current(args.package, args.pkgs) or "")


if __name__ == "__main__":
    main()
