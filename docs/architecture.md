# Architecture

Lodolite Brix is a Rust A32 machine with a modelled Versatile Express board,
a virtio-9P host share, and a browser console. The Rust implementation is
Rust Brix (`rbrix`).

## Components

- `ldlt-arm-core` — no_std A32 CPU, CP15/MMU, exception banking, traps.
- `ldlt-arm-devs` — RAM, PL011, GIC, SP804, sysregs, virtio-9P.
- `ldlt-arm9p` — 9P2000.u engine over a host filesystem.
- `rust/rbrix` — native loader, Linux runner, bare-metal ELF runner, GPU
  selftest.
- `rust/arm-linux-wasm` — wasm32 machine, Linux boot path, Lodolite terminal.
- `rust/arm-wasm` — wasm32 bare-metal machine for the game appliance.
- `web/` — browser appliance, GPU demo, 3D workload selector, Linux console.

## Linux

The Linux console boots 2.6.39.4, 3.19.8, 4.19.325, 5.15.227, and 6.19.14.

- 2.6 is pre-device-tree: ATAGS, a backported virtio-mmio transport, and a
  fixed physical RAM base.
- 3.19+ use a minimal fixed-clock VExpress DTB with PL011, SP804, GIC,
  virtio-9P, and no SP810 dependency.
- All guests mount the host share at `/mnt/share` with 9P tag `share`.
- RAM is selected per profile and passed with `mem=` (and ATAG_MEM on 2.6).
- The deterministic guest clock is `now_ns = steps × ns_per_instruction`;
  the default is 1 MHz (1000 ns per instruction). The browser exposes
  1/2/5/10 MHz profiles.

## Browser machine

`rust/arm-linux-wasm` owns the machine, guest RAM, devices, 9P backend, and
terminal. `web/linux/linux.js` only loads the boot blobs, schedules bounded
`linux_run` slices, maps input, and paints the framebuffer.

- Guest RAM is selected from 32/64/128 MiB for 2.6 and 64/128 MiB for
  3.19–6.19. The wasm machine backs 128 MiB.
- Turbo boot gives the boot phase a larger host frame budget and returns to
  the selected Speed at `~ #`.
- Sleep stops scheduling while retaining the wasm instance.
- Snapshot copies the complete wasm linear memory, gzip-compresses it, and
  stores it in IndexedDB. A matching profile restores before any boot blob is
  fetched. Snapshot keys include kernel, RAM, clock, terminal size, and asset
  version.

## Host share

The native runner exports `./share` directly. The browser packs it into
`web/linux/share.bin` and serves it through an immutable `ArchiveFs`; the
guest sees `/mnt/share`. The 9P tag is `share`.

## Build and gates

- Native Linux gates: `make linux-{2.6,3.19,4.19,5.15,6.19}-check`.
- Browser gates: `make linux-wasm-check` and the per-kernel wasm targets.
- Games/referee/GPU/web: `make referee-check`, `make game-app-check`,
  `make gpu-check`, `make web-check`.
- `make ci-local` mirrors the local CI checks.
