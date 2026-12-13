# Status

As of **2026-12-12**, Lodolite Brix runs on the Rust A32 core natively and in
the browser.

## Verified

| Capability | Evidence |
|---|---|
| Native Linux | `make linux-2.6-check`, `linux-3.19-check`, `linux-4.19-check`, `linux-5.15-check`, `linux-6.19-check` reach `~ #` |
| Browser Linux | `/linux/` boots 2.6.39.4, 3.19.8, 4.19.325, 5.15.227, and 6.19.14; `make linux-wasm-check` plus per-kernel wasm gates |
| Host share | Native `./share` and browser `share.bin` mount at `/mnt/share` with 9P tag `share` |
| RAM | 2.6: 32/64/128 MiB; 3.19–6.19: 64/128 MiB |
| Speed | Responsive / Balanced / Turbo host frame budgets |
| Clock | 1/2/5/10 MHz emulated instruction rate |
| Boot UX | Turbo boot, Sleep/Wake, Snapshot/Restore/Clear |
| Mobile input | Hidden native input + compact key bar |
| Game appliance | Nine-game ARM menu; `make game-app-check` |
| Referees | `make referee-check` → UMPIRE/Checkers 2P |
| GPU | `make gpu-check`, `make gpu-frame-check` |
| Browser site | `/`, `/linux/`, `/gpu.html`, `/spin.html` |

## Build/CI

- CI: `.github/workflows/ci.yml` runs the game/referee/9P/GPU checks and the
  wasm web/Linux gates.
- Pages: `.github/workflows/pages.yml` deploys `web/`.
- `make ci-local` runs the local mirror.

## Current limitations

- Snapshots are same-module/profile only; they invalidate on kernel, RAM,
  clock, terminal size, or asset-version changes.
- Browser snapshots require IndexedDB and CompressionStream support; otherwise
  the page cold-boots.
- The browser share is a read-only packed snapshot; native host shares are
  writable.
