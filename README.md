<p align="center">
  <a href="https://www.livive.net/">
    <img src="docs/assets/livive-banner.png" alt="Livive — interactive portfolio of games, AI/ML, vision, language, and dev tools" width="100%">
  </a>
</p>

# arm-rs-livive-net

An ARMv7-A Versatile Express emulator in JavaScript, reborn as a Rust `no_std`
state machine — a CPU and 9P engine that boot Linux, plus a nine-game bare-metal
appliance you can play in the browser.

[![CI](https://github.com/jpeckenpaugh/arm-rs-livive-net/actions/workflows/ci.yml/badge.svg)](https://github.com/jpeckenpaugh/arm-rs-livive-net/actions/workflows/ci.yml)
[![Pages](https://github.com/jpeckenpaugh/arm-rs-livive-net/actions/workflows/pages.yml/badge.svg)](https://arm-rs.livive.net/)

**▶ [Play in the browser](https://arm-rs.livive.net/)** — boot the real ARM
appliance on the Rust CPU and play UMPIRE, Chess, Minesweeper, and six more.

<p align="center">
  <a href="https://arm-rs.livive.net/">
    <img src="docs/assets/demos/latest/demo.gif" alt="30-second arm-rs appliance demo: boot the wasm32 machine, select a game, and play" width="100%">
  </a>
</p>
<p align="center"><sub>30-second appliance demo · <a href="https://arm-rs.livive.net/">Play live</a> · <a href="https://www.livive.net/p/arm-rs-livive-net/">Livive project page</a></sub></p>

## What it is

- **Two engines, four Linux images.** Based on upstream
  [`ozaki-r/arm-js`](https://github.com/ozaki-r/arm-js) at `5afce12`, the
  JavaScript ARMv7-A VExpress emulator runs beside a Rust `no_std` A32 core
  (`ldlt-arm-core`) with CP15/MMU and modelled PL011, GIC, SP804, virtio-9p,
  and sysreg devices from `ldlt-arm-devs`; every intentional JS patch is enumerated in
  [`docs/fork-delta.md`](docs/fork-delta.md) and guarded by `make fork-delta`.
- **Linux boots on the Rust CPU.** Stock Linux 3.10.29 reaches `~ #` in about
  0.4 s. Linux 2.6.39.4, 3.19.8, 4.19.325, 5.15.227 and 6.19.14 boot the same
  core; 2.6 is pre-device-tree and uses ATAGS, 3.19/4.19 run with 64 MiB,
  and 5.15/6.19 with 128 MiB. The 3.19+ kernels use a musl-static BusyBox
  1.38.0 (133 applets: `vi`, `less`, `clear`, `top`, `sed`, `awk`, `wget`,
  `nc`, …). All five share the 3.19 BusyBox 1.38.0 rootfs and mount a host
  directory over virtio-9p at `/v9fs`; 2.6 uses a backported virtio-mmio
  transport. The full 46-check guest suite runs on the 3.10 boot.
- **Linux in the browser.** `/linux/` boots 2.6.39.4, 3.19.8, 4.19.325,
  5.15.227, or 6.19.14 on the same A32 core compiled to wasm32, attaches the
  `lterm` VT100 console to `ttyAMA0`, and exposes a read-only `ArchiveFs` at
  `/v9fs` (packed from `share/`, with a two-file `DemoFs` fallback). Header
  selectors switch kernels, terminal sizes (80×24, 100×30, 132×43, and
  portrait 60×40/80×50), guest RAM, speed, and emulated clock; **Fit** scales
  the canvas to the viewport. On touch devices,
  tapping the terminal opens the native keyboard, and a compact key bar adds
  `Esc`/`Tab`/`Ctrl`/`Alt`/arrows and `Ctrl-C`/`Ctrl-D`/`Ctrl-Z`.
- **Nine-game appliance.** A freestanding ARM menu serves UMPIRE, Checkers,
  Theseus, Lokarta, Chess, Minesweeper, Colour Cube, Byte-Y-Mice, and Lokarta:
  World Maker, with 1P autopilot and 2P TCP or shared-folder referees.
- **Deterministic by construction.** Same inputs produce the same trace; a
  free-running SP804 clock, a deterministic time mode, and a seeded GPU
  hypercall keep frames and transcripts hash-stable.
- **Gated against an oracle.** CI diffs 15 ARM payloads against `qemu-arm`, runs
  mutation and determinism negative controls, and pins the 128×128 GLES frame
  hash.

## Quick start

```sh
make help             # list every reproducible scenario
make ci-local         # fork-delta + fast eval (no Docker)
make fast             # ./eval.sh --fast (Docker-free)
make check            # fast + boot + 5-payload CPU gate (needs Docker)
make rust-boot        # boot Linux 3.10 interactively on the Rust CPU
make linux-3.19-build # build Linux 3.19.8 + BusyBox 1.38.0 (Docker)
make linux-3.19-check # scripted 3.19.8 boot on the Rust CPU
make linux-4.19-build # build Linux 4.19.325 (reuses the 3.19 rootfs)
make linux-4.19-check # scripted 4.19.325 boot on the Rust CPU
make linux-5.15-build # build Linux 5.15.227 (128 MiB guest)
make linux-5.15-check # scripted 5.15.227 boot on the Rust CPU
make linux-6.19-build # build Linux 6.19.14 (GCC 10 container, 128 MiB)
make linux-6.19-check # scripted 6.19.14 boot on the Rust CPU
make linux-2.6-build  # build Linux 2.6.39.4 (ATAGS, 128 MiB)
make linux-2.6-check  # scripted 2.6.39.4 boot on the Rust CPU
node misc/headless.js # boot the stock image headlessly on the JS core
```

Browser machine and headless checks:

```sh
make web              # build the wasm32 machine and site assets
make web-check        # run the wasm machine and appliance transcript checks
make linux-wasm       # build the console + all kernels into web/linux/
make linux-wasm-check # headless 3.19 browser-console boot gate
make linux-4.19-wasm-check # headless 4.19 browser-console boot gate
make linux-5.15-wasm-check # headless 5.15 browser-console boot gate
make linux-6.19-wasm-check # headless 6.19 browser-console boot gate
make linux-2.6-wasm-check  # headless 2.6 ATAGS browser-console boot gate
make gpu-frame-check  # 128×128 ARM guest framebuffer hash (B28d)
node scripts/gpu-demo-browser-check.mjs  # headless Chrome: both /gpu.html canvases
```

The live site has four pages: the terminal appliance at `/`, the
[GPU framebuffer demo](web/gpu.html) at `/gpu.html`, the
[3D workloads](web/spin.html) selector at `/spin.html`, and the
[Linux console](web/linux/index.html) at `/linux/`. The GPU demo places
the real ARM guest's 128×128 syscall-400 frame next to the separately
published Human-in-the-Loop 320×320 host GLES sidecar, with both hashes
visible. The Linux page boots 2.6.39.4, 3.19.8, 4.19.325, 5.15.227, or
6.19.14 (header selector) with `lterm` on `ttyAMA0`.

## Documentation

| Doc | Contents |
| --- | --- |
| [Architecture](docs/architecture.md) | components, data flow, host seams, 9P engine design |
| [Status](docs/status.md) | ready, blocked, and deferred capabilities with evidence |
| [Eval](docs/eval.md) | how the test suite works and the artifact policy |
| [Fork delta](docs/fork-delta.md) | intentional JS patches and their covering artifacts |
| [Known issues](docs/known-issues.md) | reproducible defects, fixes, and repros |
| [Decisions](docs/decisions/README.md) | architecture decision records 0001–0015 |
| [Handoff](HANDOFF.md) | last-day manual: ground vs air, traps, first hour |
| [Web demo](web/README.md) | browser appliance shell, games, and input contract |
| [Docs index](docs/README.md) | all documentation and related projects |

## Project layout

```
js/        upstream ARMv7-A emulator core (ES5 global scripts)
misc/      headless Node harness, guest C clients, scenario drivers
rust/      no_std CPU, devices, 9P, wasm machine, games, referee, GPU
eval/      boot/eval suites and the static ARM payload corpus
scripts/   fork-delta, mutation, CPU/GPU differential checks
web/       wasm browser machine and Pages site (arm-rs.livive.net)
docs/      architecture, ADRs, results, reviews, sprints, journal
vendor/    game cores and research submodules
docker/    payload and appliance build images
```

## License

No `LICENSE` file is present in this repository, and upstream `ozaki-r/arm-js`
does not declare one either. Absent a license, default copyright applies; add a
`LICENSE` before redistributing or reusing this code.

-----

[![Mapped by AI-Atlas](https://getaiatlas.com/api/badge/jpeckenpaugh/arm-rs-livive-net)](https://getaiatlas.com/projects/jpeckenpaugh/arm-rs-livive-net)
