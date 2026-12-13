<p align="center">
  <a href="https://www.livive.net/">
    <img src="docs/assets/livive-banner.png" alt="Livive — interactive portfolio of games, AI/ML, vision, language, and dev tools" width="100%">
  </a>
</p>

# Lodolite Brix

**Lodolite Brix** is an ARMv7-A Versatile Express machine built on a Rust
`no_std` state machine, with a native runner and a wasm32 browser console. The
Rust implementation is **Rust Brix** (`rbrix`).

[![CI](https://github.com/jpeckenpaugh/arm-rs-livive-net/actions/workflows/ci.yml/badge.svg)](https://github.com/jpeckenpaugh/arm-rs-livive-net/actions/workflows/ci.yml)
[![Pages](https://github.com/jpeckenpaugh/arm-rs-livive-net/actions/workflows/pages.yml/badge.svg)](https://arm-rs.livive.net/)

**▶ [Play in the browser](https://arm-rs.livive.net/)** — boot the real ARM
appliance on the Rust CPU and play UMPIRE, Chess, Minesweeper, and six more.

<p align="center">
  <a href="https://arm-rs.livive.net/">
    <img src="docs/assets/demos/latest/demo.gif" alt="30-second Lodolite Brix appliance demo: boot the wasm32 machine, select a game, and play" width="100%">
  </a>
</p>
<p align="center"><sub>30-second appliance demo · <a href="https://arm-rs.livive.net/">Play live</a> · <a href="https://www.livive.net/p/arm-rs-livive-net/">Livive project page</a></sub></p>

## What it is

- **Rust A32 machine.** `ldlt-arm-core` and `ldlt-arm-devs` model an ARMv7-A
  VExpress board: CP15/MMU, PL011, GIC, SP804, sysregs, and virtio-9P.
- **Linux.** Native and browser Linux 2.6.39.4, 3.19.8, 4.19.325, 5.15.227,
  and 6.19.14 reach a BusyBox shell. 2.6 uses ATAGS; the newer kernels use a
  minimal fixed-clock DTB. All mount the host share at `/mnt/share` with 9P
  tag `share`.
- **Browser console.** `/linux/` exposes kernel, Size, guest RAM, Speed,
  emulated Clock, Fit, Turbo boot, Sleep/Wake, Snapshot/Clear, and mobile
  input controls. Snapshots restore a booted machine from IndexedDB without
  booting.
- **Games.** A freestanding ARM menu serves UMPIRE, Checkers, Theseus,
  Lokarta, Chess, Minesweeper, Colour Cube, Byte-Y-Mice, and Lokarta: World
  Maker, with 1P and 2P play.
- **Other demos.** `/gpu.html` shows a 128×128 ARM guest framebuffer next to
  the host GPU sidecar; `/spin.html` selects 3D workloads.

## Quick start

```sh
make help
make linux-3.19-build
make linux-3.19-check
make linux-4.19-check
make linux-5.15-check
make linux-6.19-check
make linux-2.6-check
make linux-wasm
make linux-wasm-check
make ci-local
```

Browser checks:

```sh
make web-check
make linux-wasm-check
make linux-4.19-wasm-check
make linux-5.15-wasm-check
make linux-6.19-wasm-check
make linux-2.6-wasm-check
make gpu-frame-check
```

## Pages

The live site has the terminal appliance at `/`, the Linux console at
`/linux/`, the GPU framebuffer demo at `/gpu.html`, and the 3D workload
selector at `/spin.html`.

## Documentation

| Doc | Contents |
| --- | --- |
| [Architecture](docs/architecture.md) | components, Linux, browser machine, 9P, snapshots |
| [Status](docs/status.md) | verified capabilities, gates, limitations |
| [Web demo](web/README.md) | browser appliance and Linux console |
| [Docs index](docs/README.md) | documentation map |

## Project layout

```
misc/      Linux builds, board/DTB definitions, neutral base rootfs
rust/      no_std CPU, devices, 9P, runners, wasm machines, games, GPU
share/     native host share; packed for the browser as share.bin
scripts/   wasm Linux gates and build helpers
web/       browser appliance, GPU/3D demos, Linux console
docs/      architecture, status, and conventions
vendor/    game cores and research submodules
```

## License

No `LICENSE` file is present in this repository. Absent a license, default
copyright applies; add a `LICENSE` before redistributing or reusing this code.

-----

[![Mapped by AI-Atlas](https://getaiatlas.com/api/badge/jpeckenpaugh/arm-rs-livive-net)](https://getaiatlas.com/projects/jpeckenpaugh/arm-rs-livive-net)
