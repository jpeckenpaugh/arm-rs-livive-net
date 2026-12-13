# Agent notes — Lodolite Brix

Lodolite Brix is the product; **Rust Brix (`rbrix`)** is the Rust implementation.
The repo contains an A32 CPU/device emulator, Linux runners, a wasm browser
machine, a terminal, a nine-game appliance, referees, and a GPU demo.

## Layout

```
rust/arm-core, arm-devs, arm9p   no_std CPU, devices, 9P (ldlt-* crates)
rust/rbrix                    native Linux / bare-metal / GPU runner
rust/arm-linux-wasm             wasm32 Linux machine + lterm
rust/arm-wasm                   wasm32 bare-metal game machine
web/                            browser appliance, GPU, 3D selector, /linux/
share/                          native host share (browser pack: share.bin)
misc/linux-*                    Linux builds and board/DTB definitions
misc/base-rootfs.cpio.lzo       neutral prebuilt userspace base for builds
scripts/linux-wasm-check.mjs    browser Linux gate
```

## Build / test

```sh
make linux-3.19-check
make linux-4.19-check
make linux-5.15-check
make linux-6.19-check
make linux-2.6-check
make linux-wasm
make linux-wasm-check
make linux-4.19-wasm-check
make linux-5.15-wasm-check
make linux-6.19-wasm-check
make linux-2.6-wasm-check
make referee-check
make game-app-check
make gpu-check
make web-check
make ci-local
```

## Linux

- Guest share: `/mnt/share`; 9P tag `share`.
- Host share: `./share`.
- 2.6 uses ATAGS and a backported virtio-mmio transport.
- 3.19+ use `vexpress-brix-*.dtb`; keep `compatible = "arm,vexpress"`.
- Okay to change `model` strings and RAM `mem=` tiers; keep assets versioned.
- Browser assets live in `web/linux/`; bump `ASSET_VERSION` and the
  `index.html` script query together when JS or assets change.

## Browser runtime

- `linux.js` schedules bounded `linux_run` slices.
- Turbo boot uses a larger host frame budget until `~ #`; Speed then applies.
- Sleep stops scheduling without touching wasm state.
- Snapshot captures full wasm linear memory to IndexedDB, versioned by kernel,
  RAM, clock, terminal size, and asset version.
- Mobile input uses a hidden native input plus a compact key bar.

## Conventions

- Do not add dated result snapshots or historical status files.
- Keep `ldlt-arm-*` and `ARM` architecture terminology.
- Use `brix`/`BRIX` for product/shared names and `rbrix`/`RBRIX` only for
  Rust-specific identifiers.
- Do not commit generated `build/` artifacts.
- Run `git diff --check` and the relevant local gates before handing off.
