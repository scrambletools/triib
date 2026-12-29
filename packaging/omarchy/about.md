[triib](https://triib.run) is a desktop app that discovers, connects and sets up AVB (IEEE 1722.1) and Milan audio and video devices on the network. It is written in Rust, open source (MIT or Apache-2.0) and runs natively on Wayland.

- The package builds from source, from three tagged archives: triib, avb-endpointd, which runs this computer's own AVB entities, and gptpd, the gPTP daemon they keep time with. No repository has the last two, so the package carries, provides and conflicts with both.
- Its install script gives one small helper, `/usr/lib/avb-endpointd/avb-netraw`, `CAP_NET_RAW`, so that triib itself runs without root, and prints what it changed. It enables no service.
- `"sync": false`: a triib release can move all three sources at once, which an upstream watch does not follow, so we send each version as a pull request, already built and tested.
