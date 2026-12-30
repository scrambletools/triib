[triib](https://triib.run) is a desktop app that discovers, connects and sets up AVB (IEEE 1722.1) and Milan audio and video devices on the network. It is written in Rust, open source (MIT or Apache-2.0) and runs natively on Wayland.

- The package builds from source, from triib's tagged archive alone.
- Its install script gives one small helper, `/usr/lib/triib/triib-netraw`, `CAP_NET_RAW`, so that triib itself runs without root, and prints what it changed. It enables no service.
- avb-endpointd and gptpd, which run AVB entities of the computer itself, are optional and not in the package. triib leaves that one feature off until they are installed.
- `"sync": false`: we send each version as a pull request, already built and tested. `"rebuild_on": ["ffmpeg"]`: triib links to FFmpeg's libraries, whose sonames move.
