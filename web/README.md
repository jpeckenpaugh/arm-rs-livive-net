# Lodolite Brix game appliance — web demo

Lodolite Brix is the product; the Rust implementation is Rust Brix (`rbrix`).
A browser `wasm32` machine runs the real freestanding ARM game appliance
(`game-appliance`) on the Rust A32 core (`rust/arm-core`). The JS hypervisor in
`hypervisor.js` only loads the ELF, moves stdin/stdout, and schedules bounded
CPU slices; the menu and all game rules live in the guest.

The guest boots straight into its own game menu, then asks for a play mode
where a game has more than one:

```text
1) Rock, Paper, Scissors    -> 1P vs computer / 2P hot-seat
2) Checkers                 -> 2P hot-seat
3) Theseus                  -> 1P autopilot puzzle
4) Lokarta                  -> 1P story
5) Chess                    -> 1P vs computer / 2P hot-seat
6) Minesweeper              -> 1P classic
7) Colour Cube              -> 1P puzzle
8) Byte-Y-Mice              -> 1P maze chase / demo auto-play
q) quit
```

The page is a single-screen appliance shell, not a project page: a compact app
bar (brand, live status, PC, info, reboot, power and source), a large terminal surface, and a
bottom action dock. The dock holds the guest-published action buttons and the
small keyboard button that slides open the raw-line form. Secondary material
(architecture, the eight games, hot-seat and debug notes, build sizes) lives in
the **About** sheet opened by the info button, so the terminal stays dominant on
phones and desktops. The shell is plain HTML/CSS with a few lines of inline JS
for the dialog; there is no framework or build step.

There is no pre-seeded match and no game logic in JavaScript. After each screen
the guest publishes the actions that are valid right now in a hidden OSC
sequence (`ESC ] 777 ; token|label ; ... BEL`); the hypervisor strips it from
the visible terminal and rebuilds the action row from it. Arrow keys control
up/down/left/right when the guest offers those actions; Space advances a guest
Step action. Typed input is hidden behind a small `⌨ debug` toggle and accepts
raw lines such as `MOVE R|P|S` and `MOVE <from> <to>`.

In Theseus autopilot, activating **Autopilot** starts host-paced continuous
stepping (700 ms); **Step** also advances/starts it, and **Take control** stops
it and returns to manual directions. The mouse is drawn as `^ > v <` to show
heading. The hypervisor module is cache-busted with `?v=` when its JS changes.

Lokarta is the textcore RPG: the guest renders sidecar ASCII art for the title,
adventurer portraits, town, forest, dialog, and battle screens, then a clean
character HUD, trimmed log, and numbered action menu. Custom names use the
hidden debug input; the normal view no longer shows the hash or internal ids.

Chess uses piece-first buttons: select a from-square, then a destination.
Chess 1P lets the guest's deterministic search answer as Black. Minesweeper is
a cursor board with Reveal/Flag; Colour Cube is a seeded 25-turn scramble with
18 face turns.

Byte-Y-Mice is the vendored deterministic maze-chase core: eat crumbs, use
cheese/shield/speed/boots, and avoid or befriend the cats and other creatures.
Walls use `+`/`-`/`|` runs and the mouse is drawn as a heading arrow (`^ > v <`). **Step** repeats the last
direction and can be host-paced by the browser's existing auto-step loop. The
**Demo auto-play** mode starts the guest's own simple crumb-seeking policy;
click **Take control** to return to manual play.

## Linux console

`/linux/` boots a real Linux + BusyBox 1.38.0 image on the same Rust A32 core
compiled to wasm32. The header selector chooses **2.6.39.4**, **3.19.8**
(default), **4.19.325**, **5.15.227**, or **6.19.14**; the page switches the
asset set, DTB (`vexpress-brix-{3.19,4.19,5.15,6.19}.dtb`), and initramfs load
address (`0x00800000` vs `0x01000000`). 2.6 is pre-device-tree: it boots from
ATAGS with no DTB and mounts `/mnt/share` over the 9P tag `share` through a
backported virtio-mmio 9P transport.
`rust/arm-linux-wasm` links the machine and the Lodolite terminal (`lterm`)
into one module; the page only schedules `linux_run` slices, maps keys, and
blits the framebuffer. Kernels are served gzipped (`Image-*.gz`) and
decompressed with `DecompressionStream`.

The **Size** selector offers 80×24 (default), 100×30, 132×43, and the portrait
60×40 and 80×50. It resizes the `lterm` grid and sends `stty cols/rows` so the
guest tty matches. **Fit** scales the canvas to the available viewport while
keeping the intrinsic framebuffer resolution. The wasm terminal is compiled
for 132×50; `.cargo/config.toml` gives the wasm machine an 8 MiB stack for the
resize scratch grid.

**RAM** selects guest-visible memory: 32/64/128 MiB for 2.6, and 64/128 MiB
for 3.19–6.19. The machine still backs 128 MiB; the kernel is capped with
`mem=`, and 2.6 also gets a matching ATAG_MEM. **Speed** sets the host frame
budget (Responsive/Balanced/Turbo) without changing guest time. **Clock** sets
the emulated instruction time scale (1/2/5/10 MHz guest rate); it is not a CPU
hardware frequency.

**Turbo boot** (on by default, remembered as `brix-linux-boot-turbo`) spends a
30 ms frame / 16 ms slice scheduler budget while the kernel boots, throttles
canvas blits to keep more CPU for the guest, and polls the visible terminal for
the `~ #` shell prompt. Once the prompt appears it restores the selected Speed
and normal per-frame rendering. It never changes guest time or Clock.

**Sleep** stops all `linux_run` scheduling and cancels the animation frame / idle
timer while keeping the wasm instance and RAM alive; **Wake** (the same button)
or any terminal click/keypress resumes instantly with no boot. Hiding the tab
auto-sleeps, but returning does not auto-wake. The status line always says
sleeping or awake.

**Snapshot** saves the current wasm terminal/CPU state to IndexedDB and
**Clear snapshot** removes it so **Reboot** cold-boots. On load, `linux.js`
tries `./snapshot.js`'s `tryRestoreSnapshot` before fetching any kernel, DTB,
initramfs, or `share.bin`; a matching snapshot (kernel, RAM, clock, size, and
asset version) restores the terminal, canvas, and scheduler without
`linux_load`/`linux_boot`/`term_resize`. Unsupported browsers or snapshot
errors fall back to a normal cold boot.

On touch devices, tapping the terminal focuses a hidden native input and opens
the device keyboard. A compact **key bar** (toggle **Keys**) adds `Esc`, `Tab`,
sticky `Ctrl`/`Alt`, arrows, `Ctrl-C`/`Ctrl-D`/`Ctrl-Z`, and `Paste`; the
kernel/Size/RAM/Speed/Clock/Fit controls are unchanged.

To make the browser `/mnt/share` (9P tag `share`) show the host `share/`
directory, `make linux-wasm` packs it into `web/linux/share.bin`. `linux.js`
fetches that bundle and copies it into the module's `ArchiveFs` before boot.
Without it, the page falls back to the built-in two-file `DemoFs` (`README`,
`hello.txt`). The bundle is read-only and committed under `web/linux/` for the
Pages deploy; set `LINUX_WASM_SHARE=DIR` to choose a different directory, or
`LINUX_WASM_SHARE=/nonexistent` to skip it.

Rebuild and check it with:

```sh
make linux-wasm
make linux-wasm-check
make linux-4.19-wasm-check
make linux-5.15-wasm-check
make linux-6.19-wasm-check
make linux-2.6-wasm-check
```

All five kernels' Images/initramfs, the four `vexpress-brix-*.dtb` files, and
`share.bin` are committed under `web/linux/` for the Pages deploy (2.6 has no
DTB and uses the backported virtio-mmio 9P transport). The app bar's terminal
icon links here from the root appliance.

## Build

From the repository root:

```sh
make web
```

This builds `rust/arm-wasm` for `wasm32-unknown-unknown`, copies it to
`web/arm-machine.wasm`, and copies `share/game-appliance` to
`web/game-appliance.elf` (build the guest first with
`sh misc/build-game-app.sh` if it is missing). `web/umpire-play.elf` is kept
for the older single-game demo.

## Local check

```sh
node scripts/game-app-check.mjs
node web/actions.check.mjs          # parser grammar, DOM-free
node scripts/arm-wasm-check.mjs     # older umpire-play transcript
node scripts/arm-gpu-frame-check.mjs  # B28d 128×128 guest framebuffer hash
node scripts/gpu-demo-browser-check.mjs  # headless Chrome, both demo canvases
python3 -m http.server 8000 --directory web
```

Open <http://localhost:8000/> for the terminal and
<http://localhost:8000/gpu.html> for the GPU framebuffer demo.

## GPU framebuffer demo

`gpu.html` shows two independent framebuffer paths in responsive cards:

| Card | Source | Frame | Evidence |
|---|---|---|---|
| ARM GPU device | real `game-appliance.elf` on `arm-machine.wasm`, syscall 400 | 128×128 RGBA8 | FNV-1a 64 `0x09bf7db223e17525` |
| Human-in-the-Loop | published `ldlt_gpu_web.wasm` host sidecar | 320×320 RGBA8 at 10 fps | per-frame SHA-256 plus 50-frame sequence SHA-256 `82020feb3d31751e9d35b9d3fc414b01b707db319fd55dc65ada1a9d65a2b496` |

The ARM card boots the guest, feeds menu item `10`, and blits
`arm_gpu_fb_ptr/len/width/height` only after `arm_gpu_present_seq()` is
non-zero. It displays `arm_gpu_fnv1a64()` and checks it against both the pinned
value and a fresh FNV pass over the framebuffer bytes; JavaScript never
synthesizes the frame.

The Human card instantiates the published GLES sidecar and calls
`gpu_run_spin(2, frame)` every 100 ms. The transparent model is composited over
a CSS checkerboard. The **host GPU sidecar** label is deliberate: this is not
ARM guest rendering. `gpu-demo-browser-check.mjs` serves the directory, loads
the page in headless Chrome, reads both canvases back, asserts the hashes and
dimensions, and writes a screenshot (default under the system temp directory;
pass `--out` to choose a path).

`ldlt_gpu_web.wasm` is the canonical published sidecar artifact copied from
the `ldlt-gpu` repository. Its sha256 is
`24ff34a36ca3ab2ba94cb4237aa704b1245b2de4b87329c41dda37e600020e06`, matching
`ldlt-gpu/web/manifest.json`. Re-copy it when the published sidecar moves.

`scripts/game-app-check.mjs` loads `share/game-appliance` into the wasm machine
and plays a scripted menu transcript: UMPIRE 1P seed 42 with `r,p,s,r,p`
(ending at hash `0x48f2082f6ae60e09`), then a Checkers opening `20 16` /
`8 12`, then a Theseus autopilot smoke test. It also verifies the machine ABI
version is 1.

## Deploy

GitHub Pages serves this directory (`main:/web`) at
<https://arm-rs.livive.net/>. `CNAME` pins the custom domain. The built
`.wasm` and `.elf` are committed because Pages has no build step in this
configuration; rebuild and re-copy them when the machine or guest changes. All
asset paths are relative so the site works from any prefix.
