# Machine knobs: guest RAM, speed, and emulated clock

**Date:** 2026-12-12

## Result

`/linux/` now exposes three machine controls in the header:

| Knob | Values | Effect |
|---|---|---|
| **RAM** | 2.6: 32/64/128 MiB; 3.19–6.19: 64/128 MiB | Guest-visible memory cap |
| **Speed** | Responsive / Balanced / Turbo | Host frame budget and wall-clock throughput |
| **Clock** | 1 / 2 / 5 / 10 MHz | Guest time per retired instruction |

Defaults preserve previous behavior: 2.6 = 128 MiB, 3.19/4.19 = 64 MiB,
5.15/6.19 = 128 MiB, Speed = Balanced, Clock = 1 MHz.

## RAM

The machine still backs **128 MiB**; the RAM knob caps what the kernel is
told to use.

- 2.6 ATAGS: `linux_set_ram_mb(mb)` sets `ATAG_MEM` and writes
  `mem=NNNM` into the command line.
- Device-tree kernels: the DTB bootargs carry a fixed-width `mem=NNNM`
  placeholder. `linux.js` replaces its three digits in the fetched DTB
  before `linux_load(kind=0)`.
- 3.19/4.19 keep a 64 MiB memory node but accept `mem=128M`; verified by
  `free` showing 128 MiB. 64 MiB remains their default.
- 5.15/6.19 use the existing 128 MiB memory node; `mem=64M` caps them
  (5.15 reports ~43 MiB `MemTotal` after kernel/initrd reservations).

The wasm arena and host allocation are unchanged. A selector change reloads
the page; it is not a live hot-plug.

## Speed

This changes only host scheduling, not guest time:

| Setting | Frame budget | Slice target | Max slices |
|---|---:|---:|---:|
| Responsive | 8 ms | 5 ms | 200 |
| Balanced | 11 ms | 8 ms | 400 |
| Turbo | 30 ms | 16 ms | 600 |

The existing adaptive chunk sizing still targets the selected slice time.
Turbo boots faster but can cause more UI jank or heat on mobile.

## Clock

The previous deterministic model was `now_ns = steps × 1000 ns`, i.e. a
**1 MHz guest instruction rate**. `linux_set_time_scale(ns)` now changes that
constant:

| Setting | ns per instruction |
|---|---:|
| 1 MHz | 1000 |
| 2 MHz | 500 |
| 5 MHz | 200 |
| 10 MHz | 100 |

This is an emulated time scale, not a CPU hardware frequency. It changes
timer deadlines, `sleep`, and BogoMIPS-style calibration, but not the host
instruction throughput or the fixed SP804 1 MHz / sysreg 24 MHz clocks.
Changing it reloads the page.

## Verification

Headless wasm gates reached the shell with non-default RAM and clock:

| Kernel | RAM | Clock | Result |
|---|---:|---:|---|
| 2.6.39.4 | 32 MiB | 10 MHz | 32.0M steps, `/v9fs` `type 9p` |
| 3.19.8 | 128 MiB | 10 MHz | 54.0M steps |
| 4.19.325 | 128 MiB | 10 MHz | 80.0M steps |
| 5.15.227 | 64 MiB | 10 MHz | 265.0M steps |
| 6.19.14 | 64 MiB | 10 MHz | 507.0M steps |

Default gates still pass for 2.6/3.19/4.19/5.15/6.19. Browser checks confirmed:

- 3.19 with `ram=128` → `free` shows 123,716 KiB total
- 5.15 with `ram=64` → `free` shows 43,372 KiB total
- 2.6 with `ram=32&clock=10&speed=turbo` → 23,332 KiB total,
  `mem=032M` in `/proc/cmdline`, 40M steps/s in Turbo

## Files

- `web/linux/index.html`, `web/linux/linux.js`
- `rust/arm-linux-wasm/src/lib.rs` (`linux_set_ram_mb`, `linux_set_time_scale`)
- `scripts/linux-wasm-check.mjs` (`--ram`, `--mhz` test options)
- DTB bootargs in `misc/linux-{3.19,4.19,5.15,6.19}/vexpress-armjs-*.dts.in`
