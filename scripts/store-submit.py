#!/usr/bin/env python3
"""Submits a release's MSIs to the Microsoft Store as an update of triib.

    scripts/store-submit.py VERSION [--dry-run]

Uses the Microsoft Store submission API for MSI and EXE apps:
https://learn.microsoft.com/windows/apps/publish/store-submission-api
Each package of the current draft keeps its languages and installer
parameters, as set in Partner Center, and gets this version's URL. The
app's first submission has to be made in Partner Center.

Reads MSSTORE_PRODUCT_ID, MSSTORE_SELLER_ID, AZURE_TENANT_ID and
AZURE_CLIENT_ID. It signs in with the GitHub Actions job's OpenID
Connect token, so there is no secret to keep. --dry-run reads the
packages and says what it would send, but changes nothing.
"""

import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

API = os.environ.get("MSSTORE_API", "https://api.store.microsoft.com")
LOGIN = os.environ.get("MSSTORE_LOGIN", "https://login.microsoftonline.com")
DOWNLOADS = os.environ.get(
    "MSSTORE_DOWNLOADS", "https://github.com/scrambletools/triib/releases/download"
)
ARCHITECTURES = ["arm64", "x64"]
# How long the Store may take to fetch and check the packages; the token
# lasts an hour.
UPLOAD_MINUTES = 40
POLL_SECONDS = float(os.environ.get("MSSTORE_POLL_SECONDS", "30"))


def request(method, url, headers=None, body=None):
    """Sends a request and returns its JSON, waiting where the API says to."""
    for attempt in range(5):
        call = urllib.request.Request(url, data=body, headers=headers or {}, method=method)
        try:
            with urllib.request.urlopen(call, timeout=120) as response:
                return json.load(response)
        except urllib.error.HTTPError as error:
            text = error.read().decode(errors="replace")
            # Only what was turned away for its rate is sent again: a
            # submission that failed some other way may have been made.
            if error.code == 429 and attempt < 4:
                time.sleep(int(error.headers.get("Retry-After") or 30))
                continue
            sys.exit(f"{method} {url.split('?')[0]}: {error.code}\n{text}")


def sign_in():
    """An access token for the API, in exchange for the job's own token."""
    url = os.environ.get("ACTIONS_ID_TOKEN_REQUEST_URL")
    if not url:
        sys.exit("No OpenID Connect token: the job needs the permission id-token: write")
    assertion = request(
        "GET",
        url + "&audience=" + urllib.parse.quote("api://AzureADTokenExchange", safe=""),
        {"Authorization": "Bearer " + os.environ["ACTIONS_ID_TOKEN_REQUEST_TOKEN"]},
    )["value"]
    form = {
        "grant_type": "client_credentials",
        "client_id": os.environ["AZURE_CLIENT_ID"],
        "client_assertion_type": "urn:ietf:params:oauth:client-assertion-type:jwt-bearer",
        "client_assertion": assertion,
        "scope": "https://api.store.microsoft.com/.default",
    }
    return request(
        "POST",
        f"{LOGIN}/{os.environ['AZURE_TENANT_ID']}/oauth2/v2.0/token",
        {"Content-Type": "application/x-www-form-urlencoded"},
        urllib.parse.urlencode(form).encode(),
    )["access_token"]


class Store:
    def __init__(self, token):
        self.product = f"{API}/submission/v1/product/{os.environ['MSSTORE_PRODUCT_ID']}"
        self.headers = {
            "Authorization": "Bearer " + token,
            "X-Seller-Account-Id": os.environ["MSSTORE_SELLER_ID"],
            "Content-Type": "application/json",
        }

    def call(self, method, path, body=None):
        """The response's data. Its errors can be mere warnings, so only
        isSuccess tells whether the call worked."""
        data = None if body is None else json.dumps(body).encode()
        answer = request(method, self.product + path, self.headers, data)
        problems = answer.get("errors") or []
        for problem in problems:
            print(f"{method} {path}: {problem.get('code')}: {problem.get('message')} ({problem.get('target')})")
        if not answer.get("isSuccess"):
            sys.exit(f"{method} {path} failed")
        if any("packageuploaderror" == str(problem.get("code")).lower() for problem in problems):
            sys.exit("The Store could not take the packages")
        return answer.get("responseData") or {}


def updated(packages, version):
    """The draft's packages, each with this version's URL."""
    result = []
    for package in packages:
        kinds = [kind.lower() for kind in package.get("architectures") or []]
        if len(kinds) != 1 or kinds[0] not in ARCHITECTURES:
            sys.exit(f"The draft has a package for {package.get('architectures')}, which triib has no MSI for")
        # The API gives every package a new ID, and nulls are not values.
        package = {k: v for k, v in package.items() if k != "packageId" and v is not None}
        package["packageUrl"] = f"{DOWNLOADS}/v{version}/triib-{version}-{kinds[0]}.msi"
        result.append(package)
    found = sorted(package["architectures"][0].lower() for package in result)
    if found != ARCHITECTURES:
        sys.exit(f"The draft has packages for {found or 'nothing'}, not one each for {ARCHITECTURES}")
    return result


def main():
    arguments = sys.argv[1:]
    dry_run = "--dry-run" in arguments
    arguments = [argument for argument in arguments if argument != "--dry-run"]
    if len(arguments) != 1 or not re.fullmatch(r"\d+\.\d+\.\d+", arguments[0]):
        sys.exit(__doc__)
    version = arguments[0]

    store = Store(sign_in())
    ongoing = store.call("GET", "/status").get("ongoingSubmissionId")
    if ongoing:
        sys.exit(f"Submission {ongoing} is still in certification; run this again once it is done")
    packages = updated(store.call("GET", "/packages").get("packages") or [], version)
    for package in packages:
        # A missing file is best found here rather than in certification.
        with urllib.request.urlopen(urllib.request.Request(package["packageUrl"], method="HEAD"), timeout=60):
            pass
    print(json.dumps(packages, indent=2))
    if dry_run:
        return

    store.call("PUT", "/packages", {"packages": packages})
    store.call("POST", "/packages/commit")
    deadline = time.monotonic() + UPLOAD_MINUTES * 60
    while True:
        time.sleep(POLL_SECONDS)
        if store.call("GET", "/status").get("isReady"):
            break
        if time.monotonic() > deadline:
            sys.exit(f"The Store had not taken the packages after {UPLOAD_MINUTES} minutes; see Partner Center")
    submission = store.call("POST", "/submit").get("submissionId")
    if not submission:
        sys.exit("The Store named no submission; see Partner Center")
    status = store.call("GET", f"/submission/{submission}/status")
    if status.get("hasFailed"):
        sys.exit(f"Submission {submission} failed; see Partner Center")
    print(f"triib {version} is submitted as {submission}: {status.get('publishingStatus')}. Certification follows.")


if __name__ == "__main__":
    main()
