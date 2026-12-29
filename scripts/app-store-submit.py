#!/usr/bin/env python3
"""Sends an uploaded build of a Mac app to App Review as an update.

    app-store-submit.py submit --bundle-id ID --version X.Y.Z --build BUILD
                        [--notes FILE]
    app-store-submit.py whats-new --version X.Y.Z [--notes FILE]

submit waits for App Store Connect to process the build, makes the
version (or renames the one being prepared), writes its What's New, and
submits it to App Review. An approved version does not go out: it waits
until a person releases it in App Store Connect, and nothing here can.
Everything else, such as the description and screenshots, carries over
from the version before, so the first version has to be submitted by hand; without one on
the App Store this stops. A version still waiting for review is taken
back and replaced; one in review, or approved and waiting to be
released, is left, and this stops.

What's New is the text in packaging/macos/whats-new.txt below its first
line, which names the version it is for; for any other version it is
"Fixes and improvements." whats-new only prints it.

It reads the App Store Connect API key, one with the App Manager role,
from ASC_KEY_FILE (its .p8 file), ASC_KEY_ID and ASC_ISSUER.
"""

import argparse
import base64
import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

API = os.environ.get("ASC_API", "https://api.appstoreconnect.apple.com")
POLL = float(os.environ.get("ASC_POLL", "30"))
PLATFORM = "MAC_OS"
# A version in one of these can still be changed.
EDITABLE = {
    "PREPARE_FOR_SUBMISSION",
    "READY_FOR_REVIEW",
    "DEVELOPER_REJECTED",
    "REJECTED",
    "METADATA_REJECTED",
    "INVALID_BINARY",
}
# One in these was approved once, so the listing is complete.
RELEASED = {"READY_FOR_DISTRIBUTION", "REPLACED_WITH_NEW_VERSION"}
FALLBACK = "Fixes and improvements."
LIMIT = 4000


def whats_new(notes, version):
    """The notes' text, where their first line names this version."""
    first, _, text = notes.partition("\n")
    text = text.strip()
    if first.strip() != version or not text:
        return FALLBACK
    if len(text) > LIMIT:
        sys.exit(f"What's New has {len(text)} characters; the App Store takes {LIMIT}.")
    return text


def encoded(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()


def token():
    """A JSON Web Token signed with the key (ES256), by openssl."""
    now = int(time.time())
    header = {"alg": "ES256", "kid": os.environ["ASC_KEY_ID"], "typ": "JWT"}
    claims = {
        "iss": os.environ["ASC_ISSUER"],
        "iat": now,
        "exp": now + 600,
        "aud": "appstoreconnect-v1",
    }
    message = ".".join(encoded(json.dumps(part).encode()) for part in (header, claims))
    der = subprocess.run(
        ["openssl", "dgst", "-sha256", "-sign", os.environ["ASC_KEY_FILE"]],
        input=message.encode(),
        stdout=subprocess.PIPE,
        check=True,
    ).stdout
    # The DER signature's two integers, each in 32 octets.
    signature, at = b"", 2
    for _ in range(2):
        length = der[at + 1]
        number = int.from_bytes(der[at + 2 : at + 2 + length], "big")
        signature += number.to_bytes(32, "big")
        at += 2 + length
    return f"{message}.{encoded(signature)}"


def call(method, path, body=None, **query):
    url = f"{API}/v1/{path}"
    if query:
        url += "?" + urllib.parse.urlencode(query)
    for attempt in range(5):
        request = urllib.request.Request(
            url,
            method=method,
            data=None if body is None else json.dumps({"data": body}).encode(),
            headers={"Authorization": f"Bearer {token()}", "Content-Type": "application/json"},
        )
        try:
            with urllib.request.urlopen(request, timeout=60) as response:
                answer = response.read()
            return json.loads(answer)["data"] if answer else None
        except urllib.error.HTTPError as error:
            detail = error.read().decode(errors="replace")
            # Only a read, or a call refused for its rate, is safe to repeat.
            again = error.code == 429 or (error.code >= 500 and method == "GET")
            if not again or attempt == 4:
                sys.exit(f"{method} {path}: {error.code}\n{detail}")
        except urllib.error.URLError as error:
            if method != "GET" or attempt == 4:
                sys.exit(f"{method} {path}: {error.reason}")
        time.sleep(POLL)


def link(kind, identifier):
    return {"data": {"type": kind, "id": identifier}}


def state(version):
    return version["attributes"]["appVersionState"]


def processed(app, version, build):
    """The build, once App Store Connect has processed it."""
    for _ in range(120):
        found = call(
            "GET",
            "builds",
            **{
                "filter[app]": app,
                "filter[version]": build,
                "filter[preReleaseVersion.version]": version,
                "filter[preReleaseVersion.platform]": PLATFORM,
            },
        )
        status = found[0]["attributes"]["processingState"] if found else "not listed yet"
        print(f"Build {build}: {status}", flush=True)
        if status == "VALID":
            return found[0]["id"]
        if status in ("FAILED", "INVALID"):
            sys.exit("App Store Connect refused the build; its email to the team says why.")
        time.sleep(POLL)
    sys.exit("App Store Connect has not processed the build in an hour.")


def withdraw(app, version):
    """Takes back a version that waits for review, so it can change."""
    for submission in call(
        "GET",
        f"apps/{app}/reviewSubmissions",
        **{"filter[platform]": PLATFORM, "filter[state]": "WAITING_FOR_REVIEW"},
    ):
        call(
            "PATCH",
            f"reviewSubmissions/{submission['id']}",
            {
                "type": "reviewSubmissions",
                "id": submission["id"],
                "attributes": {"canceled": True},
            },
        )
    for _ in range(20):
        now = call("GET", f"appStoreVersions/{version}")
        if state(now) in EDITABLE:
            return
        time.sleep(POLL)
    sys.exit("The version waiting for review could not be taken back.")


def submit(arguments, text):
    apps = call("GET", "apps", **{"filter[bundleId]": arguments.bundle_id})
    # The filter also matches ids that only begin with it.
    apps = [app for app in apps if app["attributes"]["bundleId"] == arguments.bundle_id]
    if not apps:
        sys.exit(f"There is no app {arguments.bundle_id} in App Store Connect.")
    app = apps[0]["id"]
    versions = call(
        "GET", f"apps/{app}/appStoreVersions", **{"filter[platform]": PLATFORM, "limit": 50}
    )
    if not any(state(version) in RELEASED for version in versions):
        sys.exit("No version is on the App Store yet. Submit the first one by hand.")
    same = [v for v in versions if v["attributes"]["versionString"] == arguments.version]
    if any(state(version) in RELEASED for version in same):
        sys.exit(f"{arguments.version} is on the App Store already.")
    pending = [v for v in versions if state(v) not in RELEASED]
    for version in pending:
        if state(version) not in EDITABLE | {"WAITING_FOR_REVIEW"}:
            name = version["attributes"]["versionString"]
            sys.exit(f"{name} is {state(version)}: run this again once that is over.")

    build = processed(app, arguments.version, arguments.build)
    attributes = {"versionString": arguments.version, "releaseType": "MANUAL"}
    if pending:
        identifier = pending[0]["id"]
        if state(pending[0]) == "WAITING_FOR_REVIEW":
            withdraw(app, identifier)
        call(
            "PATCH",
            f"appStoreVersions/{identifier}",
            {"type": "appStoreVersions", "id": identifier, "attributes": attributes},
        )
    else:
        identifier = call(
            "POST",
            "appStoreVersions",
            {
                "type": "appStoreVersions",
                "attributes": {"platform": PLATFORM, **attributes},
                "relationships": {"app": link("apps", app)},
            },
        )["id"]
    for localization in call("GET", f"appStoreVersions/{identifier}/appStoreVersionLocalizations"):
        call(
            "PATCH",
            f"appStoreVersionLocalizations/{localization['id']}",
            {
                "type": "appStoreVersionLocalizations",
                "id": localization["id"],
                "attributes": {"whatsNew": text},
            },
        )
    call(
        "PATCH",
        f"appStoreVersions/{identifier}/relationships/build",
        {"type": "builds", "id": build},
    )

    # Going out is a person's decision, so one that would do so by itself
    # is not submitted.
    version = call("GET", f"appStoreVersions/{identifier}")
    if version["attributes"].get("releaseType") != "MANUAL":
        sys.exit("The version is not set to wait for its release by hand: not submitted.")

    # One left open by an earlier try is used again.
    waiting = call(
        "GET",
        f"apps/{app}/reviewSubmissions",
        **{"filter[platform]": PLATFORM, "filter[state]": "READY_FOR_REVIEW"},
    )
    submission = (
        waiting[0]
        if waiting
        else call(
            "POST",
            "reviewSubmissions",
            {
                "type": "reviewSubmissions",
                "attributes": {"platform": PLATFORM},
                "relationships": {"app": link("apps", app)},
            },
        )
    )["id"]
    if not call("GET", f"reviewSubmissions/{submission}/items"):
        call(
            "POST",
            "reviewSubmissionItems",
            {
                "type": "reviewSubmissionItems",
                "relationships": {
                    "reviewSubmission": link("reviewSubmissions", submission),
                    "appStoreVersion": link("appStoreVersions", identifier),
                },
            },
        )
    call(
        "PATCH",
        f"reviewSubmissions/{submission}",
        {
            "type": "reviewSubmissions",
            "id": submission,
            "attributes": {"submitted": True},
        },
    )
    print(f"{arguments.bundle_id} {arguments.version} ({arguments.build}) is submitted to App Review.")
    print("Once approved, it waits to be released in App Store Connect.")


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    commands = parser.add_subparsers(dest="command", required=True)
    for name in ("submit", "whats-new"):
        command = commands.add_parser(name)
        command.add_argument("--version", required=True)
        command.add_argument("--notes", default="packaging/macos/whats-new.txt")
        if name == "submit":
            command.add_argument("--build", required=True)
            command.add_argument("--bundle-id", required=True)
    arguments = parser.parse_args()
    with open(arguments.notes, encoding="utf-8") as file:
        text = whats_new(file.read(), arguments.version)
    print(text, flush=True)
    if arguments.command == "submit":
        submit(arguments, text)


main()
