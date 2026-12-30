# Releasing triib

Everything a release ships is built from this repository:

| Path | What |
|---|---|
| `data/run.triib.desktop` | Desktop entry |
| `data/run.triib.metainfo.xml` | AppStream metadata, with the release history |
| `data/icons/triib-icon.svg` | The app icon, which `scripts/make-icons.sh` renders into `data/icons/hicolor/` (which every package picks up), `data/icons/triib-1024.png` for macOS and `packaging/windows/triib.ico` |
| `packaging/licenses/` | The licenses of the fonts triib carries, from scramble-ui |
| `scripts/third-party.py` | Writes `docs/THIRD-PARTY.md` after the dependencies change; CI checks it |
| `scripts/cross-setup.sh` | Sets up an x86_64 Ubuntu to cross-compile for RISC-V |
| `scripts/dist-install.sh` | Installs a build of triib and triib-cli and the files above into a system layout; the Linux packages use it, with the avb repository's own `scripts/dist-install.sh` for avb-endpointd |
| `packaging/nfpm.yaml`, `packaging/linux/postinstall.sh` | Debian, RPM and Arch packages, made with nfpm, which grant `avb-netraw` `CAP_NET_RAW` as they install and run `packaging/linux/endpoint-check` |
| `packaging/arch/triib/` | The PKGBUILD, for Omarchy and anyone building it on Arch, which builds triib from source and whose install script does the same |
| `packaging/omarchy/`, `scripts/omarchy-recipe.py`, `.github/workflows/omarchy.yml` | The recipe for the Omarchy Package Repository, and what prepares the first request and changes to it, as [Omarchy](#omarchy) says |
| `packaging/windows/` | Windows MSI (WiX 5) and zip, made by `build.ps1` |
| `packaging/windows/winget/`, `packaging/windows/winget.ps1` | winget's manifests, whose hashes and product codes the script takes from the MSIs |
| `scripts/store-submit.py` | Submits the MSIs to the Microsoft Store |
| `.github/workflows/windows-stores.yml` | Prepares both when a release is published and submits them once approved, as [winget and the Microsoft Store](#winget-and-the-microsoft-store) says |
| `packaging/macos/` | triib.app and its installer package, made by `bundle.sh --pkg` around `distribution.xml`, signed and notarized as [macOS signing](#macos-signing) says, with the capture access helper |
| `.github/workflows/release.yml` | Builds all of them for a tag and drafts the GitHub release once the installer tests pass |
| `packaging/tests/` | The installer tests: each package installed, upgraded, run and removed in a clean system, as [Installer tests](#installer-tests) says |
| `site/`, `scripts/build-site.sh`, `.github/workflows/site.yml` | The website, published to GitHub Pages whenever it changes on main or a release is published, its download table filled in from the latest release |
| `site/i18n/`, `scripts/site-i18n.py` | The website's text in every language, built into the pages; `docs/GLOSSARY.md` says how |
| `scripts/site-screenshots.sh` | Renders the website's screenshots into `docs/screenshots` from the test bench |

Each package is built for x86_64 and ARM64 on GitHub's runners of that
architecture, and the Linux packages also for RISC-V, cross-compiled by
`scripts/cross-setup.sh` and checked under QEMU. A Raspberry Pi has no
package of its own: with a 64-bit system it takes the ARM64 one, which is
tested on Raspberry Pi OS. On macOS that is a
package for Apple Silicon (`arm64`) and one for Intel Macs (`x86_64`),
the Intel one on macOS 15, GitHub's last Intel runner. `bundle.sh
--arch x86_64` also builds the Intel package on an Apple Silicon Mac,
whose own test then runs it under Rosetta; for the video preview, its
`FFMPEG_DIR` comes from `scripts/ffmpeg-build.sh` with the target
`x86_64-apple-darwin`, which needs nasm.

Packages are built with `TRIIB_PRODUCTION=1`, which makes the installed
copy: settings in `triib.toml` (`~/.config` on Linux, `%APPDATA%\triib`
on Windows, `~/Library/Application Support/triib` on macOS), cache under
`triib`, app ID `run.triib` (`run.triib.Triib` for a Flatpak).
Builds without it are development builds, which keep their own.

## What each system needs

triib sends and receives raw Ethernet, which each system guards:

- **Linux:** the `CAP_NET_RAW` capability, held only by
  `/usr/lib/triib/triib-netraw`, which opens raw sockets for `triib` and
  `triib-cli`, and `/usr/lib/avb-endpointd/avb-netraw`, which does for
  `avb-endpointd`. triib runs without avb-endpointd and gptpd, less this
  computer's own entities. The .deb, .rpm and Arch
  packages set it when they install (`setcap`, from libcap). The tarball
  cannot; after unpacking, run `sudo setcap cap_net_raw+ep` on
  `usr/lib/triib/triib-netraw` and `usr/lib/avb-endpointd/avb-netraw`, and `sudo systemd-sysusers
  gptpd.conf` for gptpd's group. There is no AppImage or Flatpak,
  as neither can carry the capability. The packages depend on ALSA's and
  PipeWire's libraries for audio, PipeWire's for the virtual audio
  devices of this computer's streams, on RealtimeKit for the stream
  threads' realtime priority and on ethtool and iproute2 (iproute and
  iproute-tc on Fedora, which keeps `tc` apart) for `avb-link@`, and
  recommend polkit, whose rules let the person at the computer start
  the link units and gptpd. They carry
  avb-endpointd, which runs the host entities, from the avb repository's
  release that `AVB_ENDPOINTD_VERSION` in the release workflow and
  `_avb_endpointd` in the PKGBUILD name, built beside triib: the daemon,
  `avb-netraw`, the person's `avb-endpointd@.service`, the link units
  and their polkit rule. No distribution carries gptpd, which runs gPTP
  for the host entities, so every package carries it too, built from
  the gptp tag that `GPTPD_VERSION` and `_gptpd` name: the daemon,
  `gptpd@.service`, its polkit rule and its group, which installing
  makes. Each package provides avb-endpointd and gptpd and conflicts
  with their own packages, so installing it is all host entities take;
  the .deb and .rpm also replace gptpd's own package, which releases up
  to 1.3.0 came with, so apt and dnf swap it out rather than refuse.
  avb-endpointd reads the grandmaster's time from
  gptpd's time file in /run/gptpd, which everyone can read. As they
  install, the packages say when no wired interface has a PTP hardware
  clock, which using this computer as an AVB endpoint requires, with the
  Ethernet cards that have one and that no Wi-Fi card can serve yet.
  They also say what installing changes on the system and why: the
  capability, avb-endpointd's user service, RealtimeKit, the link units
  and their polkit rule, and gptpd's unit, group and rule.
- **macOS:** read and write access to the BPF devices, `/dev/bpf*`,
  which are root's alone at every start. The installer package puts
  `triib.app` in /Applications, links `triib-cli` into /usr/local/bin,
  adds the user installing it to the `access_bpf` group, and installs the
  launch daemon `run.triib.bpf`, which opens the
  devices to that group at every start. Wireshark's ChmodBPF uses the
  same group, so either serves both. Group membership takes effect at
  the next login. `sudo "/Library/Application Support/triib/uninstall"`
  removes it all. The installer's first page says all this before
  anything is installed. macOS never hands its own AVB entity the
  commands written to BPF, so triib reaches that entity through Apple's
  AudioVideoBridging framework, which needs nothing more. As it opens,
  the installer warns when the Mac has no AVB Ethernet port, one whose
  controller has a realtime queue, which using this Mac as an AVB
  endpoint requires; the install goes on either way.
- **Windows:** Npcap, from https://npcap.com. Its license does not let
  other installers carry it, so the MSI looks for it and, when it is
  missing, offers Npcap's download page on its last page instead of
  opening triib; triib itself says the same, with a link, until Npcap is
  installed. Npcap installed with "Restrict Npcap driver's access to
  Administrators only" makes triib need to run as administrator, which
  triib explains. The MSI installs for the current user, with no
  administrator prompt, and puts triib's folder on the user's PATH for
  triib-cli. Its last page says that this computer cannot be an AVB
  endpoint on Windows.

## Updates

triib's Settings has scramble-ui's Check for Updates row (see
scramble-ui's `docs/UPDATES.md`). It reads `update.json` and
`update.json.sig` from the latest published release, refuses a manifest
that isn't signed with triib's key, and checks each download's size and
SHA-256 against it. Only builds made with `TRIIB_PRODUCTION=1` show the
row.

| Install | How it updates |
|---|---|
| MSI, also from winget or the Microsoft Store, and zip | The helper installs the new one once triib quits, then starts it |
| macOS `.pkg` | The same, through Apple's `installer` behind one password prompt, once `pkgutil` finds the package signed by Scramble Tools LLC and notarized |
| .deb, .rpm | The same, through pkexec; then `systemctl --user try-restart 'avb-endpointd@*.service'` moves this computer's entities onto the new avb-endpointd |
| Arch, ready-made or built | A notice with the command that builds the latest release's `PKGBUILD` |
| Tarball | A notice, as a new `triib-netraw` needs root to get `CAP_NET_RAW` back |
| Homebrew | A notice with `brew upgrade --cask triib` |

The release workflow writes the manifest from the files it built, with
scramble-ui's `scripts/update-manifest.py` at the revision triib pins,
and signs it with the `UPDATE_SIGNING_KEY` secret. It stops when that
key's public half isn't the one in `crates/triib/src/update.rs`. The
private key lives only in that secret and in an offline copy the owner
keeps; `update-manifest.py keygen` made it. Never replace a release's files by
hand after the draft is made: their hashes would no longer match the
signed manifest, and every update to that release would fail.

A release with the updater can only update to a later one. Anyone on
1.5.7 or older updates by hand once.

## Steps

1. Update the version in `Cargo.toml`, the workspace version and the
   versions of the `triib-*` crates under `[workspace.dependencies]`, and
   run `cargo check` so `Cargo.lock` follows; update `pkgver` in
   `packaging/arch/triib/PKGBUILD`, with `pkgrel` back to 1, and add a
   `<release>` to the metainfo. `GPTPD_VERSION` in
   `.github/workflows/release.yml` names the gptpd release every Linux
   package builds in from its tag; it must already be tagged, and the
   PKGBUILD's `_gptpd` and its source checksum must match it.
2. Write the version's section in `CHANGELOG.md`, as `## [X.Y.Z]`; the
   release notes are taken from it, or made by GitHub when there is none.
   Changes go under `## [Unreleased]` as they land, which the release
   renames to `## [X.Y.Z] - YYYY-MM-DD`.
3. Try the packaging without releasing: run the Release workflow by hand
   (Actions, Release, Run workflow), which builds every package as an
   artifact and runs the installer tests on them, or with "Packages to
   build" only one system's, such as
   `gh workflow run release.yml -f only=windows`.
4. Tag and push: `git tag vX.Y.Z && git push origin vX.Y.Z`. The workflow
   checks that the tag matches `Cargo.toml`, builds the packages and
   drafts a release with them, the signed `update.json`, `SHA256SUMS`,
   and a `PKGBUILD` with the source checksum filled in, beside its
   `triib.install`. Check the draft, that every file is in it,
   and publish it, not as a prerelease, by hand or with `gh` signed in as yourself: publishing
   rebuilds the website, whose download table, Download button and specs
   take the version and the links from the latest release. A release
   published with a workflow's own token starts nothing; then run
   `gh workflow run site.yml --ref main`. A row whose files the release
   lacks is left out. A release number is `{v}` in the translations, so
   they need nothing new; changed sentences do (see
   `scripts/site-i18n.py check`). Then check that triib.run shows the new
   version, as `curl -s "https://triib.run/?x=$(date +%s)" | grep -c X.Y.Z`
   does past the cache. If the version-bump commit changed `site/`, its
   push already deployed the site under the same commit, and GitHub Pages
   can keep serving that copy though the release's deploy reports success
   (actions/deploy-pages#383). Run `gh workflow run site.yml --ref main`
   again, which replaces it.
   Publishing also prepares the MSIs for winget and the Microsoft Store
   in the Windows stores workflow, which waits for the owner to approve
   the version before it submits them. For a release published with a
   workflow's own token, start it with
   `gh workflow run windows-stores.yml -f version=X.Y.Z`.
5. Omarchy: nothing for a new version, once triib is in its repository:
   Omarchy's bot follows the published releases. Only a release that
   changes `packaging/omarchy/PKGBUILD` or its `triib.install` needs a
   pull request, as [Omarchy](#omarchy) says.

## Installer tests

GitHub's runners have far more installed than the computers triib goes
to, which can hide what a package leaves out: Windows runners have the
Visual C++ runtime, which a fresh Windows lacks. So the release workflow
tests each package in a clean system, as someone installing it would
meet it, and drafts the release only once every test passes. Each test
installs the last release's package first, when there is an older one,
so the new one upgrades it, and removes triib at the end.

| Package | Where | What |
|---|---|---|
| .deb, .rpm | Fresh containers of Debian 13, Ubuntu 24.04 and 26.04 and Fedora 44, x86_64 and ARM64; the same for RISC-V, under QEMU, with Fedora's RISC-V group's image; Raspberry Pi OS (trixie) for ARM64, as Debian 13 with the Pi's archive, holding gptpd's and avb-endpointd's own packages for triib to replace | `packaging/tests/linux/test-package.sh`: installs with the package's dependencies only, then checks its files, `CAP_NET_RAW`, the endpoint check's warning, that every shared library is found, each program's version as a regular user, raw Ethernet as that user, and the window opening and drawing under a headless sway; then that removing leaves nothing |
| Arch, ready-made | Fresh containers of Arch Linux, Arch Linux ARM and, under QEMU, Arch Linux RISC-V, the ports' from `menci/archlinuxarm` | The same test |
| Arch, from the PKGBUILD | Fresh containers of Arch Linux and Arch Linux ARM | `build-arch.sh` builds the PKGBUILD from this tree, gptpd's source included, then the same test, with gptpd's files and its version checked too |
| MSI | GitHub's Windows Server 2025 and Windows 11 ARM runners | `packaging/tests/windows/test-msi.ps1`: checks every DLL the programs import against those Windows itself provides, then installs and checks the files, the entry in Apps, the PATH, the Start menu shortcut, each program and the window; then that uninstalling leaves nothing |
| MSI, x64 | A Windows Server 2022 container, which has nothing installed | The same, without the window |
| .pkg | Fresh macOS 15 and 26 runners for Apple Silicon, and macOS 15 for Intel | `packaging/tests/macos/test-pkg.sh`: that the programs are built for the Macs the package installs on, Gatekeeper's verdict on a downloaded copy, that the programs link only macOS's own libraries and run on the oldest macOS the app claims, then installs and checks the app, triib-cli, the BPF launch daemon and access for the user, and the window; then that the uninstall script leaves nothing |

To run one by hand:

- Linux, with Docker: `packaging/tests/linux/run.sh debian:13
  dist/triib_X.Y.Z-1_amd64.deb [previous.deb]`. For Raspberry Pi OS:
  `packaging/tests/linux/run.sh raspios:trixie
  dist/triib_X.Y.Z-1_arm64.deb - gptpd_*.deb avb-endpointd_*.deb`.
- Windows, on a computer without triib installed, as it installs and
  removes it: `powershell -ExecutionPolicy Bypass -File
  packaging\tests\windows\test-msi.ps1 -Msi triib-X.Y.Z-x64.msi`. For a
  fully clean Windows 11, run it in Windows Sandbox.
- macOS, on a Mac without triib installed, with sudo:
  `packaging/tests/macos/test-pkg.sh triib-X.Y.Z-arm64.pkg`, or
  `triib-X.Y.Z-x86_64.pkg` on an Intel Mac.

When a new DLL fails the Windows check, link it in or install it beside
triib; add it to the script's list only when every Windows triib
supports provides it.

## Windows code signing

Until releases are signed, Windows shows SmartScreen's warning for the
MSI and the programs. The workflow signs them with Microsoft's Azure
Artifact Signing once the repository variables `AZURE_CLIENT_ID`,
`AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`, `AZURE_SIGNING_ENDPOINT`,
`AZURE_SIGNING_ACCOUNT` and `AZURE_CERTIFICATE_PROFILE` are set, signing
in with GitHub's OpenID Connect token as the environment `release`. The
signing account, identity validation and certificate profile are shared
with prev; the app registration, whose ID is `AZURE_CLIENT_ID`, is
triib's own, and triib.run is its publisher domain, verified by
`site/.well-known/microsoft-identity-association.json`. The app
registration has a federated credential for this repository with the
issuer `https://token.actions.githubusercontent.com`, the audience
`api://AzureADTokenExchange` and the subject
`repo:scrambletools@339924107/triib@1406492142:environment:release`.
GitHub puts the organization's and repository's IDs in the subject, so
the portal's GitHub Actions scenario, which leaves them out, does not
match; the azure/login step prints the subject a run presents. The
subject changes when the repository moves to another organization, as
it did from scrambletoolsllc in December 2026, and the credential must
change with it.

## winget and the Microsoft Store

Publishing a release runs `.github/workflows/windows-stores.yml`, which
prepares its x64 and ARM64 MSIs for both, by their URLs in the release:
it writes and checks winget's manifests and reads the Store's listing.
Nothing goes out without the owner's approval of that version. The jobs
that submit run in the environment `stores`, whose required reviewer is
the owner: GitHub sends them a request, and Review deployments on the
run's page approves or rejects it. A request not answered within 30 days
fails. While the environment requires no reviewer, those jobs are
skipped with a warning. Prereleases are left out. To run it by hand, for
one store or both:

    gh workflow run windows-stores.yml -f version=X.Y.Z -f only=winget

Setting up the approval, once: in the repository's Settings,
Environments, make `stores`, turn on Required reviewers with the owner
as the reviewer, and leave Prevent self-review off, as the owner is also
who publishes the release.

**winget.** The package is `ScrambleTools.triib`. The workflow fills in
the manifests in `packaging/windows/winget/`, and Microsoft's
wingetcreate opens a pull request with them in microsoft/winget-pkgs,
where Microsoft's checks and moderators take it from there. The first
version goes the same way as later ones. It needs the secret
`WINGET_TOKEN` in the environment `stores`: a classic personal access
token with only the `public_repo` scope, as wingetcreate takes no
fine-grained one. The pull requests come from that token's account, which
has to accept Microsoft's contributor agreement on the first. When a
pull request asks for a change to the manifests, make it in the
templates too, or the next version undoes it.

**Microsoft Store.** The Store lists the same MSIs and downloads them from
the release. `scripts/store-submit.py` gives each package of the listing
the new version's URL and submits it for certification, leaving the
description and everything else as Partner Center has it. The Store does
not update an MSI people have installed; triib's Check for Updates does.
Setting it up, once:

1. Open a company developer account in Partner Center, signed in with a
   work account of the Entra tenant in `AZURE_TENANT_ID`, so the two are
   connected. It is free; Microsoft verifies the company.
2. Reserve the name triib as an MSI or EXE app, and make the first
   submission by hand, as the API can't. Add two packages of type MSI, with
   the release's URLs of `triib-X.Y.Z-x64.msi` and
   `triib-X.Y.Z-arm64.msi` and the installer parameters `/qn`. Declare that
   triib depends on a non-Microsoft driver, explain Npcap in the
   certification notes, and begin the description with it: the Store's
   policy 10.2.4 generally allows no such driver, but considers those
   certified by Microsoft case by case.
3. In Partner Center, under Account settings, Users, add the Entra
   application of `AZURE_CLIENT_ID` with the Manager role. The workflow
   signs in as it does for [signing](#windows-code-signing), so no secret
   is needed, but the application needs a second federated credential like
   the one there, whose subject ends in `:environment:stores`.
4. Once the first submission is live, set the repository variables
   `MSSTORE_PRODUCT_ID`, the app's Partner Center ID, and
   `MSSTORE_SELLER_ID`, from Account settings, and run the workflow by hand.

Only one submission can be in certification at a time. When a release
comes before the last one is through, the job fails and says so; run it
again by hand once Partner Center shows that one published.

## The App Store edition

`packaging/macos/bundle.sh --app-store` builds triib for the Mac App
Store, one app for Apple Silicon and Intel. The `app-store` feature
(`triib_store::paths::APP_STORE`) makes it differ from triib.run's:

- It runs in Apple's sandbox, as `packaging/macos/app-store.entitlements`
  opens it: the network, Downloads, and files and folders the person
  chooses. A folder chosen in Settings is kept by a security-scoped
  bookmark (`sandbox_macos.rs`).
- It reaches ATDECC through an Ethernet channel of Apple's Network
  framework (raw-ether's `ethernet-channel` feature), not the BPF
  devices, so nothing is installed beside the app. It takes the
  entitlement `com.apple.developer.networking.custom-protocol`, which
  the app ID has with the Custom Network Protocol capability, and which
  its provisioning profile then carries.
- macOS 27 hides the addresses of the Mac's interfaces, which triib needs
  as a controller, from an app without the entitlement
  `com.apple.developer.networking.topology-observation`: the Network
  Topology Observation capability, carried the same way.
- While it is open, the channel takes AVB's control messages from macOS on
  that interface, so the Mac's own AVB entity answers no other
  controller; triib says so in the Entities view. The entity is not
  shown, and neither is Listen.
- It does not listen for gPTP, so the network map lacks this Mac's place.
- It has no video preview, no triib-cli, and no check for new versions,
  which the App Store brings.

The App Store workflow builds it signed ad hoc, without those
entitlements, as macOS ends an app that has them without a profile. That
one finds no devices, and `packaging/tests/macos/test-app-store.sh` checks the rest.
To try it on a network, or for the App Store, `bundle.sh` signs it with
the identity in `TRIIB_SIGN_IDENTITY` (Apple Development, or Apple
Distribution), takes the provisioning profile of that kind for
`run.triib` in `TRIIB_PROFILE`, and signs the package with the Mac
Installer Distribution identity in `TRIIB_INSTALLER_IDENTITY`. Each
upload of a version needs a higher `TRIIB_BUILD`.

`scripts/store-screenshots.sh` draws the App Store's screenshots, of a
stage network made up for them (`store_pictures.rs`), at the 2880 by 1800
pixels it takes.

### Updates on the App Store

Publishing a release prepares it for the App Store too: the Mac App
Store workflow (`mac-app-store.yml`) builds that edition from the tag,
signs it for the store, has Apple validate it, uploads it, and makes the
version in App Store Connect with `scripts/app-store-prepare.py`. The
packages for macOS on GitHub and triib.run stay as they are, and do not
wait for Apple. Until the variable `MAC_APP_STORE` is `true` a release
sends nothing.

**Two steps are the owner's alone**, both in App Store Connect, for each
version:

1. Submitting it to App Review, once it is prepared: Add for Review, then
   Submit for Review.
2. Releasing it, once approved: it waits as "Pending Developer Release"
   until Release This Version is pressed.

Publishing the release on GitHub is neither approval, and no script or
workflow may take either step.

- What's New is `packaging/macos/whats-new.txt`: its first line names
  the version it is for, the text below is what the App Store shows. It
  must not mention other systems, nor what that edition lacks. For a
  version it does not name, the App Store shows "Fixes and
  improvements."
- The description, screenshots and answers carry over from the version
  before. So the first version is made in App Store Connect, its build
  uploaded by running the workflow by hand with `upload`. Choose
  "Manually release this version" for it too.
- A version prepared and not yet submitted is replaced by the next one.
  While one waits for review, is in review, or is approved and not yet
  released, the workflow stops and changes nothing: run its failed job
  again later.
- `packaging/tests/macos/private-apis.sh` stops the workflow when the app
  uses private Apple APIs, which App Review refuses. winit's
  `_wantsKeyDownForEvent:` and ten undocumented cursors are to be settled
  before the first submission, with its `macos-public-api` feature.
- Run by hand with `check`, it builds and signs, and has Apple validate
  the package, without uploading it.

It runs in the environment `release` too, takes `APPLE_API_ISSUER` from
[macOS signing](#macos-signing), and reads:

| Name | Kind | Holds |
|---|---|---|
| `MAC_APP_STORE` | variable | `true` to send releases to the App Store |
| `APP_STORE_APP_IDENTITY` | variable | `Apple Distribution: <team name> (<team ID>)`, exactly as the certificate names it |
| `APP_STORE_INSTALLER_IDENTITY` | variable | `3rd Party Mac Developer Installer: <team name> (<team ID>)`, from the Mac Installer Distribution certificate |
| `APP_STORE_API_KEY_ID` | variable | The ID of an App Store Connect API key with the App Manager role, as the notary key's Developer role does not make versions |
| `APP_STORE_APP_P12` | secret | The Apple Distribution certificate with its private key, a .p12 file in base64 |
| `APP_STORE_INSTALLER_P12` | secret | The Mac Installer Distribution certificate, likewise |
| `APP_STORE_P12_PASSWORD` | secret | The password of both .p12 files |
| `APP_STORE_PROFILE` | secret | The Mac App Store Connect provisioning profile of `run.triib`, in base64 |
| `APP_STORE_API_KEY` | secret | The API key's .p8 file in base64 |

The two certificates, their password and the API key belong to the team,
so its other Mac apps can use the same ones, kept as secrets and
variables of the GitHub organization. The profile is triib's own, and so
is `MAC_APP_STORE`. `scripts/app-store-prepare.py` takes the app's bundle
ID, version and notes, and works for any of them.

`scripts/app-store-secrets.sh` checks the certificates, the profile and
the API key and saves them all, but not `MAC_APP_STORE`.

The certificates and the profile last a year; a renewed certificate needs
a new profile.

## Omarchy

triib is to reach Omarchy through the Omarchy Package Repository, whose
recipes are in [omarchy-pkgs](https://github.com/omacom/omarchy-pkgs).
Omarchy's Install > Package menu installs from it and from Arch's own
repositories. triib is not in it yet.

An app gets in, and its recipe changes, by a pull request there, which one of
their maintainers has to approve for building and then merge. Their
`AGENTS.md` asks not to submit "unrequested third-party apps without a
clear Omarchy use case", so they may decline triib. A merged version is
on their `edge` channel within minutes, and on `rc` and `stable` when
they next promote those.

Once triib is in, new versions need nothing from us and no approval.
`.omarchy/package.json` there has an upstream watch on triib's GitHub
releases, which Omarchy's bot reads every six hours. For a new version it
opens a pull request with the `pkgver` and checksum changed, which merges
by itself when their builds and tests pass. `"rebuild_on": ["ffmpeg"]`
has it rebuild the version they have when FFmpeg moves, as triib links to
its libraries. So:

- Publish a release only once all its files are in it. The bot ignores
  drafts and prereleases, and takes any other release as it finds it.
- Never move a published release's tag: the bot has the checksum of its
  source archive.

The bot changes nothing else in the recipe. The first request, and a
change to the recipe, such as a new dependency or build step, is a pull
request of ours. A release that needs one can fail to build there, or
lack a new dependency when run, until it is merged, so send it as soon as
the release is published.

The Omarchy workflow (`omarchy.yml`) prepares those. **No release starts
it.** Run it by hand, with `gh workflow run omarchy.yml -f tag=vX.Y.Z`, or
without a tag for the latest release, and for a change to the recipe with
`-f change="what changes and why"`, which becomes the pull request's text:

1. It takes the `PKGBUILD` and `triib.install` in `packaging/omarchy`,
   with the release's version and checksum, into a copy of omarchy-pkgs
   (`scripts/omarchy-recipe.py`). It stops when Omarchy has that recipe
   already, and raises `pkgrel` when it has that version with another one.
2. It runs their checks of a recipe, builds the package with their tools
   on both architectures, triib's tests included, and installs, runs and
   removes the x86_64 one as the installer tests do.
3. It leaves the commit as a patch in the run's artifacts. Only where the
   variable `OMARCHY_FORK` names a fork of omarchy-pkgs, and the secret
   `OMARCHY_FORK_KEY` holds a deploy key that can write to it, does it
   push a branch there and link the filled-in form of the pull request.
   Neither is set.

It never opens a pull request: the owner does. The first one publishes
triib on Omarchy, and needs the owner's approval.

The workflow warns when Omarchy's maintainers stopped the bot from
following triib, or changed the recipe since the version they have.

Omarchy's package carries neither avb-endpointd nor gptpd: they are
optional dependencies, and this computer's own entities stay off until
avb-endpointd is installed, and keep gPTP time once gptpd is. triib runs
without them only in releases after 1.8.0, so the first request has to be
for a later one.

## macOS signing

Releases carry Scramble Tools' Developer ID signatures and are
notarized, so Gatekeeper opens a downloaded copy without asking, and
macOS keeps the microphone and audio recording permissions Listen needs
across updates, as every release is signed by the same team. They are
always the organization's certificates, never a personal one: the
workflow checks each signature against the identity its variables name.

`bundle.sh` signs both programs with the hardened runtime, which
notarization asks for, and gives the app the
`com.apple.security.device.audio-input` entitlement
(`packaging/macos/triib.entitlements`), without which the hardened
runtime keeps the microphone from it. It signs with the identity named
in `TRIIB_SIGN_IDENTITY` where it is set, else ad hoc, from the keychain
in `TRIIB_SIGN_KEYCHAIN`, unlocked with `TRIIB_SIGN_KEYCHAIN_PASSWORD`,
and the package with `TRIIB_INSTALLER_IDENTITY`. Given an App Store
Connect API key, `TRIIB_NOTARY_KEY` (its .p8 file), `TRIIB_NOTARY_KEY_ID`
and `TRIIB_NOTARY_ISSUER`, it has Apple's notary service check the
package, waits for it, and staples the ticket to the package.

The release workflow's macOS job runs in the environment `release` and
reads:

| Name | Kind | Holds |
|---|---|---|
| `MACOS_APP_IDENTITY` | variable | `Developer ID Application: <team name> (<team ID>)`, exactly as the certificate names it |
| `MACOS_INSTALLER_IDENTITY` | variable | `Developer ID Installer: <team name> (<team ID>)` |
| `APPLE_API_KEY_ID` | variable | The App Store Connect API key's ID |
| `APPLE_API_ISSUER` | variable | Its issuer ID |
| `MACOS_APP_P12` | secret | The Developer ID Application certificate with its private key, a .p12 file in base64 |
| `MACOS_INSTALLER_P12` | secret | The Developer ID Installer certificate with its private key, likewise |
| `MACOS_P12_PASSWORD` | secret | The password of both .p12 files |
| `APPLE_API_KEY` | secret | The API key's .p8 file in base64 |

Until `MACOS_APP_IDENTITY` is set the job signs ad hoc. Once it is, the
job imports both identities into a keychain of its own for the run,
signs and notarizes, then checks that both programs are signed by
`MACOS_APP_IDENTITY`, the package by `MACOS_INSTALLER_IDENTITY`, that the
package is notarized with its ticket stapled, and that Gatekeeper
accepts the package and the app; any of them failing fails the run.

Only the team's Account Holder can create Developer ID certificates, at
developer.apple.com under Certificates: Developer ID Application and
Developer ID Installer, each with the G2 Sub-CA, from a certificate
signing request whose private key stays with whoever made it. The notary
key is an App Store Connect team key with the Developer role, and its
.p8 file can be downloaded only once. The current certificates expire
on November 15, 2027; a renewed one needs its secret replaced, and its
variable too if the team's name has changed. No App ID or provisioning
profile is needed: the microphone entitlement is not one Apple
restricts.

For development builds a self-signed code signing certificate does, as
macOS keeps the permissions for every build signed by the same
certificate; quit the app before rebuilding it, as one that asks while
its bundle is rewritten loses them.
