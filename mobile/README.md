# triib on a phone or tablet

A companion to triib on a computer: it finds triib on the local network, pairs with it once, and shows and
changes its AVB network. It is a workspace of its own until triib moves to the same scramble-ui.

In triib on the computer, turn on Settings, "Allow phones and tablets". The first time, both screens show six
digits: compare them, then confirm on both. A firewall must let TCP port 17221 through.

## Trying it

- In a window: `cargo run`.
- Without AVB devices: `cargo run -p triib-link --example bench "Studio" 0` in the folder above stands in for triib.
- In a simulator, on a Mac with Xcode and `xcodegen`: `ios/build.sh iphonesimulator`, then
  `ios/test.sh target/iphonesimulator/triib.app shots iPhone`.
- For an iPhone: `ios/build.sh iphoneos` makes the app unsigned.
