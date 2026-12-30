#!/usr/bin/env python3
"""Puts an app's released PKGBUILD into a checkout of omarchy-pkgs, the
recipes of Omarchy's package repository, and writes the link that opens
the filled-in form of the pull request with it.

    omarchy-recipe.py add --package NAME --recipe DIR --pkgs CHECKOUT
                          [--previous DIR] [--rebuild-on DEPENDENCY...]
    omarchy-recipe.py current --package NAME --pkgs CHECKOUT
    omarchy-recipe.py link --package NAME --recipe DIR --about FILE
                          --head OWNER:REPO:BRANCH [--new] [--tested TEXT]

add copies the PKGBUILD in DIR, and the install script it names, to
pkgbuilds/NAME, for the architectures Omarchy has. The first time it also
writes .omarchy/package.json, which keeps Omarchy's bot from following
the app's releases by itself: with "sync": false a version reaches
Omarchy only by a pull request that a person opens. --rebuild-on has the
bot rebuild that same version when a dependency it links to moves. After that Omarchy's
own package.json stays. It stops when Omarchy has this version or a later
one, and warns when its maintainers changed the recipe since --previous,
the released recipe of the version they have, as add would undo that.
It prints "new" or "update".

current prints the version Omarchy has, or nothing.

link only prints the link: nothing here opens a pull request. The text is
FILE's for a --new package, then what --tested says.
"""

import argparse
import difflib
import json
import re
import shutil
import sys
import urllib.parse
from pathlib import Path

UPSTREAM = "omacom/omarchy-pkgs"
BRANCH = "master"
ARCHES = ("x86_64", "aarch64")


def field(recipe, name):
    """A plain scalar of a PKGBUILD, or None."""
    found = re.search(rf"^{name}=(.*)$", recipe, re.M)
    return found.group(1).strip("'\"") if found else None


def number(version):
    if not re.fullmatch(r"\d+(\.\d+)*", version or ""):
        sys.exit(f"not a released version: {version}")
    return tuple(int(part) for part in version.split("."))


def for_omarchy(recipe):
    """The released recipe, for the architectures Omarchy builds."""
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
    """What Omarchy gets of the recipe in directory: name to text."""
    recipe = (directory / "PKGBUILD").read_text()
    if re.search(r"^\s*(\w+sums(_\w+)?=\()?\s*'SKIP'", recipe, re.M):
        sys.exit("the PKGBUILD leaves a checksum out: use the one of a release")
    result = {"PKGBUILD": for_omarchy(recipe)}
    install = field(recipe, "install")
    if install:
        result[install] = (directory / install).read_text()
    return result


def current(package, pkgs):
    path = pkgs / "pkgbuilds" / package / "PKGBUILD"
    return field(path.read_text(), "pkgver") if path.exists() else None


def warn_changes(previous, target):
    """Says what Omarchy changed in the recipe we sent them last."""
    for name, text in files(previous).items():
        path = target / name
        theirs = path.read_text() if path.exists() else ""
        # Their bot's rebuilds move pkgrel.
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
    if has and number(has) >= number(version):
        sys.exit(f"Omarchy has {args.package} {has}, so {version} is nothing new to it")
    if has and args.previous:
        warn_changes(args.previous, target)
    (target / ".omarchy").mkdir(parents=True, exist_ok=True)
    for name, text in new.items():
        (target / name).write_text(text)
    metadata = target / ".omarchy" / "package.json"
    if not metadata.exists():
        values = {"source": "local", "sync": False}
        if args.rebuild_on:
            values["rebuild_on"] = args.rebuild_on
        metadata.write_text(json.dumps(values, indent=2) + "\n")
    elif json.loads(metadata.read_text()).get("sync") is not False:
        print("::warning::Omarchy's package.json lets its bot follow releases by itself, "
              "without anyone's approval of a version", file=sys.stderr)
    print("update" if has else "new")


def link(args):
    recipe = (args.recipe / "PKGBUILD").read_text()
    version = field(recipe, "pkgver")
    title = f"Add {args.package} {version}" if args.new else f"{args.package}: update to {version}"
    parts = [args.about.read_text().strip()] if args.new else [
        f"Updates {args.package} to [{version}]({field(recipe, 'url')}/releases/tag/v{version})."]
    if args.tested:
        parts.append(args.tested)
    query = urllib.parse.urlencode(
        {"expand": "1", "title": title, "body": "\n\n".join(parts)}, quote_via=urllib.parse.quote)
    print(f"https://github.com/{UPSTREAM}/compare/{BRANCH}...{args.head}?{query}")


def main():
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    commands = parser.add_subparsers(dest="command", required=True)
    for name, run in (("add", add), ("current", None), ("link", link)):
        command = commands.add_parser(name)
        command.set_defaults(run=run)
        command.add_argument("--package", required=True)
        if name != "link":
            command.add_argument("--pkgs", type=Path, required=True)
        if name != "current":
            command.add_argument("--recipe", type=Path, required=True)
        if name == "add":
            command.add_argument("--previous", type=Path)
            command.add_argument("--rebuild-on", nargs="+")
        if name == "link":
            command.add_argument("--about", type=Path, required=True)
            command.add_argument("--head", required=True)
            command.add_argument("--new", action="store_true")
            command.add_argument("--tested")
    args = parser.parse_args()
    if args.run:
        args.run(args)
    else:
        print(current(args.package, args.pkgs) or "")


if __name__ == "__main__":
    main()
