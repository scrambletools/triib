# triib on a phone or tablet

A companion to triib on a computer: it finds triib on the local network, pairs with it once, and shows and
changes its AVB network. It is a workspace of its own.

In triib on the computer, turn on Settings, "Allow phones and tablets". The first time, both screens show six
digits: compare them, then confirm on both. A firewall must let TCP port 17221 through.

## Trying it

- In a window: `cargo run`.
- Without AVB devices: `cargo run -p triib-link --example bench "Studio" 0` in the folder above stands in for triib.
- In a simulator, on a Mac with Xcode and `xcodegen`: `ios/build.sh iphonesimulator`, then
  `ios/test.sh target/iphonesimulator/triib.app shots iPhone`.
- For an iPhone: `ios/build.sh iphoneos` makes the app unsigned.

## TestFlight and the App Store

The Companion app workflow builds the app for real devices, as triib's version, and signs it for the App Store, as the
artifact `app-store-package-ios`, kept for a day. It sends nothing to Apple: the Upload workflow of
scrambletools/publishing does. From a version's tag it is a release, and from anything else a trial, which only
TestFlight's internal testers get.

It shares the certificate and variable of the Mac App Store workflow (`docs/RELEASING.md`), and needs the secret
`APP_STORE_PROFILE_IOS`, which publishing's `scripts/app-store-signing.py` saves. Until that is there, it signs nothing.

A trial tells Apple that it needs no encryption documents. A release doesn't say yet, and Upload refuses it until it
does: the app has standard encryption of its own (TLS), for which Apple wants a French declaration where it is sold in
France.
