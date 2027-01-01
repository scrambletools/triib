# Releasing triib

Everything a release ships is built from this repository:

| Path | What |
|---|---|
| `data/run.triib.desktop` | Desktop entry |
| `data/run.triib.metainfo.xml` | AppStream metadata, with the release history |
| `data/icons/triib-icon.svg` | The app icon, which `scripts/make-icons.sh` renders into `data/icons/hicolor/` (which every package picks up), `data/icons/triib-1024.png` for macOS and `packaging/windows/triib.ico` |
| `packaging/licenses/` | The licenses of the fonts triib carries, from scramble-ui |
| `scripts/third-party.py` | Writes `docs/THIRD-PARTY.md` and the notices every package carries, `packaging/third-party/THIRD-PARTY-LICENSES.txt`, after the dependencies change; CI checks both |
| `packaging/third-party/texts/` | License texts of parts that come without their own, for that script |
| `scripts/cross-setup.sh` | Sets up an x86_64 Ubuntu to cross-compile for RISC-V |
| `scripts/dist-install.sh` | Installs a build of triib and triib-cli and the files above into a system layout; the Linux packages use it, with the avb repository's own `scripts/dist-install.sh` for avb-endpointd |
| `packaging/nfpm.yaml`, `packaging/linux/postinstall.sh` | Debian, RPM and Arch packages, made with nfpm, which grant `triib-netraw` `CAP_NET_RAW` as they install and run `packaging/linux/endpoint-check` |
| `packaging/linux/downloads.sh`, `packaging/linux/install.sh` | The archive the website offers for each Linux system and processor |
| `packaging/arch/daemons/` | avb-endpointd's and gptpd's Arch packages, made with nfpm |
| `packaging/arch/triib/` | The PKGBUILD, for Omarchy and anyone building it on Arch, which builds triib from source and whose install script does the same |
| `packaging/omarchy/`, `scripts/omarchy-recipe.py`, `.github/workflows/omarchy.yml` | The recipe for the Omarchy Package Repository, and what prepares and tests it, as [Omarchy](#omarchy) says |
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
  packages set it when they install (`setcap`, from libcap).

  avb-endpointd, which runs the host entities, and gptpd, which runs gPTP
  for them, come as packages of their own, always named `avb-endpointd`
  and `gptpd`, which foon and plaa share. No distribution has either, so
  every release has both beside triib's package. The .deb and .rpm ones
  are the files of the releases that `AVB_ENDPOINTD_VERSION` and
  `GPTPD_VERSION` in the release workflow name. The Arch ones are built
  from the same tags with `packaging/arch/daemons/`. Up to 1.8.0 triib's
  packages carried both and conflicted with their own packages, so
  installing the three together replaces 1.8.0's copies. On Arch 1.8.0
  updates triib alone, so the package prints how to install the two after
  an update from 1.8.0 or earlier, and the Entities view copies the same
  command while avb-endpointd is missing.

  The website offers one archive for each system and processor,
  `triib-X.Y.Z-SYSTEM-PROCESSOR.tar.gz`, made by `packaging/linux/downloads.sh`:
  the three packages and `install.sh`, which installs them with the
  system's package manager and keeps any that is installed in a newer
  version. `install.sh` is the same file in triib, foon and plaa, so
  change it in all three. The single packages stay on the release for the
  updater. Keep `.sig` files out of the Arch archives, as pacman reads
  them by itself.

  The tarball carries both daemons and cannot set the capability; after
  unpacking, run `sudo setcap cap_net_raw+ep` on
  `usr/lib/triib/triib-netraw` and `usr/lib/avb-endpointd/avb-netraw`,
  and `sudo systemd-sysusers gptpd.conf` for gptpd's group. There is no
  AppImage or Flatpak, as neither can carry the capability.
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
| Arch, ready-made or built | The same with `pacman -U`, from 2.0.0 on; up to 1.8.0, a notice with the command that builds the latest release's `PKGBUILD` |
| Arch, from a repository such as Omarchy's | A notice with the system's own update command |
| Tarball | A notice, as a new `triib-netraw` needs root to get `CAP_NET_RAW` back |
| Homebrew | A notice with `brew upgrade --cask triib` |

Of a .deb, .rpm or Arch target's files, the updater leaves out a helper
that isn't installed and any package installed in the same or a newer
version, so it never takes avb-endpointd or gptpd back.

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
   `<release>` to the metainfo. `AVB_ENDPOINTD_VERSION`
   and `GPTPD_VERSION` in `.github/workflows/release.yml` name the
   releases of both that go out beside triib's packages; each must be
   published. Never ship either older than the newest one in the current
   releases of triib, plaa and foon, as apt refuses an install that would
   go back.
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
   request through the shared process, as [Omarchy](#omarchy) says.

There is no AUR step. The AUR has closed registration indefinitely, so
triib can't be published there. Arch users install the ready-made
package from the release, or build it from the release's `PKGBUILD`.

## Outside contributions

Everyone who wrote a commit in an outside pull request has to accept
`CLA.md` first. `.github/workflows/cla.yml` asks them, sets the status
`cla` and records who accepted on the branch `cla-signatures`. It runs
when someone comments on a pull request and every six hours, so a new one
can wait that long to be asked; `gh workflow run cla.yml` checks every
open one at once.

It does not block merging, does not read `Co-authored-by` lines, and no
outsider has accepted through it yet. Until one has, check by hand before
merging that each author posted the sentence themselves, and look for
`Co-authored-by` lines. A commit the owner makes on github.com in an
outside pull request, such as with Update branch, leaves `cla` failed, as
its author can't be proven: check that one by hand too.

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
| .deb, .rpm | Fresh containers of Debian 13, Ubuntu 24.04 and 26.04 and Fedora 44, x86_64 and ARM64; the same for RISC-V, under QEMU, with Fedora's RISC-V group's image; Raspberry Pi OS (trixie) for ARM64, as Debian 13 with the Pi's archive, without avb-endpointd and gptpd | `packaging/tests/linux/test-package.sh`: installs with the package's dependencies only, then checks its files, `CAP_NET_RAW`, the endpoint check's warning, that every shared library is found, each program's version as a regular user, raw Ethernet as that user, the window opening under X11, with only the libraries the package brings, and the window opening and drawing under a headless sway; then that removing leaves nothing |
| Arch, ready-made | Fresh containers of Arch Linux, Arch Linux ARM and, under QEMU, Arch Linux RISC-V, the ports' from `menci/archlinuxarm` | The same test |
| Arch, from the PKGBUILD | Fresh containers of Arch Linux and Arch Linux ARM | `build-arch.sh` builds the PKGBUILD from this tree, then the same test, without avb-endpointd and gptpd |
| The website's Linux archives | The same containers, except Raspberry Pi OS's | `packaging/tests/linux/run-install.sh`: unpacks the archive and runs `install.sh` twice, then checks that the three packages are installed |
| MSI | GitHub's Windows Server 2025 and Windows 11 ARM runners | `packaging/tests/windows/test-msi.ps1`: checks every DLL the programs import against those Windows itself provides, then installs and checks the files, the entry in Apps, the PATH, the Start menu shortcut, each program and the window; then that uninstalling leaves nothing |
| MSI, x64 | A Windows Server 2022 container, which has nothing installed | The same, without the window |
| .pkg | Fresh macOS 15 and 26 runners for Apple Silicon, and macOS 15 for Intel | `packaging/tests/macos/test-pkg.sh`: that the programs are built for the Macs the package installs on, Gatekeeper's verdict on a downloaded copy, that the programs link only macOS's own libraries and run on the oldest macOS the app claims, then installs and checks the app, triib-cli, the BPF launch daemon and access for the user, and the window; then that the uninstall script leaves nothing |

To run one by hand:

- Linux, with Docker: `packaging/tests/linux/run.sh debian:13
  dist/triib_X.Y.Z-1_amd64.deb - dist/avb-endpointd_*_amd64.deb
  dist/gptpd_*_amd64.deb`, with an older package to upgrade from in place
  of the `-`. For Raspberry Pi OS, the image is `raspios:trixie`.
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

**Microsoft Store.** On hold: Microsoft has been asked whether triib's need
for Npcap can be accepted, and a Store version would be an MSIX package
with triib's own updates off. Do not reserve the name or follow the
steps below, which are for the MSIs, until that is settled.

The Store lists the same MSIs and downloads them from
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
(`APP_STORE` in `edition.rs`) makes it differ from triib.run's:

- It runs in Apple's sandbox, as `packaging/macos/app-store.entitlements`
  opens it: the network, Downloads, and files and folders the person
  chooses. A folder chosen in Settings is kept by a security-scoped
  bookmark (`scramble-system`'s `sandbox`).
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

The tag of a version also starts the Mac App Store workflow
(`mac-app-store.yml`). It builds that edition, signs it for the store,
checks it, and leaves the package and What's New for one day as the
run's artifact `app-store-package`. **It sends nothing to Apple.**
Uploading a package and preparing its version in App Store Connect is
done outside this repository, for all of Scramble Tools' Mac apps, and
no App Store Connect key for it is kept here. The packages for macOS on
GitHub and triib.run stay as they are, and do not wait for Apple.

**Two steps are the owner's to approve**, for each version: submitting it
to App Review, and releasing it once approved. A tag or a published
release is neither approval.

- `packaging/macos/whats-new.txt` holds What's New: its first line names
  the version it is for, the text below is what the App Store shows. It
  must not mention other systems, nor what that edition lacks.
- `packaging/tests/macos/private-apis.sh` stops the workflow when the app
  uses private Apple APIs, which App Review refuses. The
  `app-store` feature turns on winit's `macos-public-api`, which leaves
  its private methods out. Before the first submission, try the resize
  cursors on macOS 15, and on macOS 14 or earlier, where they are to be
  arrows, and Ctrl-Tab and Ctrl-Esc.
- Run by hand, it builds from the branch given, and marks the app
  `TFInternalTestingOnly`: Apple then offers that build to internal
  testers in TestFlight, and never for sale. Where the signing is not
  set up, it signs ad hoc, and names the artifact
  `app-store-package-unsigned`; a tag then builds nothing.

It reads:

| Name | Kind | Holds |
|---|---|---|
| `APP_STORE_APP_IDENTITY` | variable | `Apple Distribution: <team name> (<team ID>)`, exactly as the certificate names it |
| `APP_STORE_INSTALLER_IDENTITY` | variable | `3rd Party Mac Developer Installer: <team name> (<team ID>)`, from the Mac Installer Distribution certificate |
| `APP_STORE_P12` | secret | Both certificates with their private keys, one .p12 file in base64 |
| `APP_STORE_P12_PASSWORD` | secret | The .p12 file's password |
| `APP_STORE_PROFILE` | secret | The Mac App Store Connect provisioning profile of `run.triib`, in base64 |

The two certificates belong to the team and sign its other Mac apps too;
the profile is triib's own. The script that saves these for every app is
kept outside this repository.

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
request of ours, which goes through the shared process in
[publishing](https://github.com/scrambletools/publishing) and never from
this repository. That process has no step for Omarchy yet, so nothing can
be sent until it has. A release that needs one can fail to build there, or
lack a new dependency when run, until it is merged, so send it as soon as
the release is published.

The Omarchy workflow (`omarchy.yml`) prepares and tests the recipe, and
sends nothing. **No release starts it.** Run it by hand, with
`gh workflow run omarchy.yml -f tag=vX.Y.Z`, or without a tag for the latest release, and for a change to the recipe with
`-f change="what changes and why"`, which becomes the pull request's text:

1. It takes the `PKGBUILD` and `triib.install` in `packaging/omarchy`,
   with the release's version and checksum, into a copy of omarchy-pkgs
   (`scripts/omarchy-recipe.py`). It stops when Omarchy has that recipe
   already, and raises `pkgrel` when it has that version with another one.
2. It runs their checks of a recipe, builds the package with their tools
   on both architectures, triib's tests included, and installs, runs and
   removes the x86_64 one as the installer tests do.
3. It keeps the commit as a patch, the recipe, and the pull request's
   text (`request.md`) in the run's `omarchy-recipe` artifact, for the
   shared process to send.

The first request publishes triib on Omarchy, and needs the owner's
approval.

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
