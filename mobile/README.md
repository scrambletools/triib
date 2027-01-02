# triib on a phone or tablet

A companion to triib on a computer: it finds triib on the local network, pairs with it once, and shows and
changes its AVB network. It is a workspace of its own.

In triib on the computer, turn on Settings, "Allow phones and tablets". The first time, both screens show six
digits: compare them, then confirm on both. A firewall must let TCP port 17221 through.

The gear at the top opens the app's own settings: light or dark, its color, and animations.

## Trying it

- In a window: `cargo run`.
- Without AVB devices: `cargo run -p triib-link --example bench "Studio" 0` in the folder above stands in for triib.
- In a simulator, on a Mac with Xcode and `xcodegen`: `ios/build.sh iphonesimulator`, then
  `ios/test.sh target/iphonesimulator/triib.app shots iPhone`.
- For the App Store's pictures: the Store pictures workflow, started by hand.
- For an iPhone: `ios/build.sh iphoneos` makes the app unsigned.

## TestFlight and the App Store

The Companion app workflow builds the app for real devices, as triib's version, and signs it for the App Store, as the
artifact `app-store-package-ios`, kept for a day. It sends nothing to Apple: the Upload workflow of
scrambletools/publishing does. From a version's tag it is a release, and from anything else a trial, which only
TestFlight's internal testers get.

It shares the certificate and variable of the Mac App Store workflow (`docs/RELEASING.md`), and needs the secret
`APP_STORE_PROFILE_IOS`, which publishing's `scripts/app-store-signing.py` saves. Until that is there, it signs nothing.

The app tells Apple that it needs no encryption documents, which holds while all its encryption is Apple's own. The
workflow checks that.
