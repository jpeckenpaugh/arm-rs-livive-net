# Resizable Linux browser console (3.19 / 4.19)

**Date:** 2026-12-12

## Result

`https://arm-rs.livive.net/linux/` now offers terminal viewport presets and a
Fit mode, ported from the Lodolite Terminal demo:

| Size | Grid | Notes |
|---|---|---|
| 80×24 | 960×480 px | default |
| 100×30 | 1200×600 px | |
| 132×43 | 1584×860 px | widest |
| 60×40 | 720×800 px | portrait |
| 80×50 | 960×1000 px | portrait |

The **Size** selector resizes the `lterm` grid immediately. The page also
sends `stty cols C rows R` so the guest tty matches: `stty size` then reports
`40 60`, `30 100`, `43 132`, etc.

**Fit** scales the canvas to the available viewport (CSS width/height) while
keeping the intrinsic framebuffer resolution and pixelated rendering. The size
and Fit state are kept in `?size=` / `?fit=1` and `localStorage`.

## Verification

- `make linux-wasm-check` and `make linux-4.19-wasm-check` pass.
- A wasm probe resized through 80×24, 60×40, 100×30 and 132×43 and confirmed
  both `term_fb_*` and the guest's `stty size`.
- Browser: `?size=60x40&fit=1` gives a 720×800 framebuffer scaled to 510×567;
  switching to 100×30 resets the CSS scale, and 80×50 re-fits. No console
  errors.

## Implementation

- `rust/arm-linux-wasm`: `Terminal<132, 50, 256>`, `term_resize(cols, rows)`,
  default 80×24 after `linux_boot`.
- `.cargo/config.toml`: 8 MiB wasm stack. `Terminal::resize` builds a
  full-size scratch grid on the stack; the default stack is too small for
  132×50 plus the boot frames.
- `web/linux/linux.js`: `SIZES`, size/Fit controls, query/localStorage state,
  `syncCanvas`, `applyFit`, and the guest `stty` sync.
- `web/linux/index.html`: Size selector and Fit checkbox; script/wasm
  cache-busters.
- The same controls serve both the 3.19.8 and 4.19.325 kernels.
