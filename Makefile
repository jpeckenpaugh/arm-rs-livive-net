#
# Common entry points:
#   make help            list targets
#
# Everything is also runnable directly; these targets just pin the commands.

SHELL   := /bin/sh
PYTHON  ?= python3
NODE    ?= node
DOCKER  ?= docker
IMAGE   ?= brix-payload-builder:py312
# Resolve the cached tag's digest with: make image-digest
PAYLOAD_IMAGE_DIGEST ?= sha256:94694772c85baaf5e63db7a7e55c8695aadd56072e33022efc8f70e584f31312
PAYLOAD_IMAGE ?= brix-payload-builder@$(PAYLOAD_IMAGE_DIGEST)
SHARE   ?= ./share
GAME    ?= umpire
# Reference Lokarta checkout for the World Maker generator/oracle gate.
WORLD_MAKER_REF ?= ../lokarta
# Pinned 128x128 GPU demo hash from rbrix --gpu-selftest (B28).
GPU_HASH ?= 0x09bf7db223e17525

.PHONY: help all ci-local image-digest check arm9p-native-test \
        linux-3.19-build linux-3.19-share linux-3.19-boot linux-3.19-check \
        linux-4.19-build linux-4.19-share linux-4.19-boot linux-4.19-check \
        linux-5.15-build linux-5.15-share linux-5.15-boot linux-5.15-check \
        linux-6.19-build linux-6.19-share linux-6.19-boot linux-6.19-check \
        linux-2.6-build linux-2.6-boot linux-2.6-check linux-2.6-wasm-check \
        linux-wasm linux-wasm-check linux-wasm-serve linux-4.19-wasm-check linux-5.15-wasm-check linux-6.19-wasm-check \
        web web-check game-core-test referee-test referee-selftest referee-check \
        referee-demo game-app game-app-check world-maker-check \
        gpu-protocol-test gpu-device-test gpu-selftest gpu-selftest-negative \
        gpu-app gpu-check gpu-check-negative gpu-frame-check spin-page-check

help:
	@printf '%s\n' \
	  '  make image-digest    print the pinned payload image digest' \
	  '  make arm9p-native-test  cargo test the native 9P HostFs (fast)' \
	  '  make linux-3.19-build  build Linux 3.19.8 in the pinned Docker builder' \
	  '  make linux-3.19-boot   boot 3.19.8 with $(LINUX_319_SHARE) at /mnt/share (unlimited)' \
	  '  make linux-3.19-check  scripted 3.19.8 boot to the guest shell' \
	  '  make linux-4.19-build  build Linux 4.19.325 with the pinned builder' \
	  '  make linux-4.19-boot   boot 4.19.325 with $(SHARE) at /mnt/share (unlimited)' \
	  '  make linux-4.19-check  scripted 4.19.325 boot to the guest shell' \
	  '  make linux-5.15-build  build Linux 5.15.227 with the pinned builder' \
	  '  make linux-5.15-boot   boot 5.15.227 with $(SHARE) at /mnt/share (unlimited)' \
	  '  make linux-5.15-check  scripted 5.15.227 boot to the guest shell' \
	  '  make linux-6.19-build  build Linux 6.19.14 with the pinned builder' \
	  '  make linux-6.19-boot   boot 6.19.14 with $(SHARE) at /mnt/share (unlimited)' \
	  '  make linux-6.19-check  scripted 6.19.14 boot to the guest shell' \
	  '  make linux-2.6-build   build Linux 2.6.39.4 (ATAGS, 128 MiB)' \
	  '  make linux-2.6-boot    boot 2.6.39.4 natively (ATAGS, interactive)' \
	  '  make linux-2.6-check   scripted 2.6.39.4 native shell gate' \
	  '  make linux-wasm       build the browser console + all kernel assets' \
	  '  make linux-wasm-check headless 3.19 browser-console boot gate' \
	  '  make linux-4.19-wasm-check headless 4.19 browser-console boot gate' \
	  '  make linux-5.15-wasm-check headless 5.15 browser-console boot gate' \
	  '  make linux-6.19-wasm-check headless 6.19 browser-console boot gate' \
	  '  make linux-2.6-wasm-check headless 2.6 ATAGS browser-console boot gate' \
	  '  make linux-wasm-serve serve web/ at http://localhost:8080/linux/' \
	  '  make umpire          build the guest JSONL/menu clients (Docker)' \
	  '  make umpire-demo     JSONL client vs expected/basic.events' \
	  '  make umpire-play     interactive menu client transcript + hash' \
	  '  make umpire-core     run share/umpire-play bare-metal on the Rust core' \
	  '  make umpire-core-check  bare-metal transcript vs qemu-arm (Docker)' \
	  '  make game-core-test  cargo test the game/referee core (fast)' \
	  '  make referee-test    referee-cli TCP + shared-folder transport tests' \
	  '  make referee-selftest  in-process UMPIRE + Checkers two-client transcripts' \
	  '  make referee-check   game-core tests + referee tests + both selftests' \
	  '  make referee-demo    two real socket clients against one referee (GAME=)' \
	  '  make game-app        build the ARM appliance menu (Docker)' \
	  '  make game-app-check  scripted menu/game transcript on the wasm machine' \
	  '  make world-maker-check  World Maker data drift + reference oracle (WORLD_MAKER_REF=$(WORLD_MAKER_REF))' \
	  '  make gpu-protocol-test  GPU command protocol unit tests (fast)' \
	  '  make gpu-device-test    sibling ldlt-gpu-device + reference scene tests (fast)' \
	  '  make gpu-selftest       host-only 128x128 reference render + hash' \
	  '  make gpu-app         run the appliance and choose menu item 10 (GPU demo)' \
	  '  make gpu-check       build the appliance and assert the pinned GPU hash (Docker)' \
	  '  make gpu-check-negative  corrupt-stream control must fail loudly' \
	  '  make gpu-frame-check  browser wasm GPU framebuffer path + pinned hash' \
	  '  make spin-page-check  headless Chrome 3D workload selector + pinned hashes (local Chrome)' \
	  '  make web            build the wasm32 browser machine + site assets' \
	  '  make web-check      headless wasm machine + game appliance checks' \

all: check

check: arm9p-native-test game-core-test referee-check web-check world-maker-check gpu-check

ci-local: arm9p-native-test game-core-test referee-check web-check world-maker-check \
          gpu-protocol-test gpu-device-test gpu-selftest

image-digest:
	@printf '%s\n' "pinned:  $(PAYLOAD_IMAGE)"
	@$(DOCKER) image inspect $(IMAGE) --format '{{index .RepoDigests 0}}'

















# Native (std) HostFs backing the Rust virtio-9p device.
arm9p-native-test:
	cargo test --manifest-path rust/arm9p-native/Cargo.toml

RUST_BOOT_ARGS ?=
RUST_BOOT_MAX_STEPS ?= 0




# Linux 3.19.8: last 3.x kernel, built in a pinned Debian buster container.
# The DTB is the custom Lodolite Brix vexpress tree with DT initrd handoff.
LINUX_319_DIR ?= build/linux-3.19
LINUX_319_IMAGE ?= $(LINUX_319_DIR)/Image-3.19.8
LINUX_319_DTB ?= $(LINUX_319_DIR)/vexpress-brix-3.19.dtb
LINUX_319_INITRAMFS ?= $(LINUX_319_DIR)/initramfs-3.19.8.cpio.gz
# The 3.19 initramfs always mounts the virtio-9P tag at /mnt/share. Default the
# host side to ./share so `make linux-3.19-boot` works out of the box.
LINUX_319_SHARE ?= $(SHARE)
LINUX_319_9P_ARGS ?= --9p $(LINUX_319_SHARE) --9p-tag share
LINUX_319_MAX_STEPS ?= 0

linux-3.19-build:
	./misc/linux-3.19/build.sh

linux-3.19-share:
	@if [ -n "$(LINUX_319_SHARE)" ]; then \
	    mkdir -p "$(LINUX_319_SHARE)"; \
	    chmod 0755 "$(LINUX_319_SHARE)"; \
	fi

linux-3.19-boot: linux-3.19-share
	cargo run --release --quiet --manifest-path rust/rbrix/Cargo.toml -- \
	    --boot --image $(LINUX_319_IMAGE) --dtb $(LINUX_319_DTB) \
	    --initramfs $(LINUX_319_INITRAMFS) --max-steps $(LINUX_319_MAX_STEPS) \
	    $(LINUX_319_9P_ARGS) $(RUST_BOOT_ARGS)

linux-3.19-check: linux-3.19-share
	$(PYTHON) scripts/rust_boot_check.py --timeout $${RUST_BOOT_TIMEOUT:-300} \
	    --image $(LINUX_319_IMAGE) --dtb $(LINUX_319_DTB) \
	    --initramfs $(LINUX_319_INITRAMFS) $(LINUX_319_9P_ARGS)

# Linux 4.19.325: LTS with the same vexpress board/boot protocol. The
# initramfs is the 3.19 BusyBox rootfs loaded at 16 MiB (a 4.19 Image is
# larger than 3.19's 6.3 MiB).
LINUX_419_DIR ?= build/linux-4.19
LINUX_419_IMAGE ?= $(LINUX_419_DIR)/Image-4.19.325
LINUX_419_DTB ?= $(LINUX_419_DIR)/vexpress-brix-4.19.dtb
LINUX_419_INITRAMFS ?= $(LINUX_419_DIR)/initramfs-4.19.325.cpio.gz
LINUX_419_INITRAMFS_BASE ?= 0x01000000
LINUX_419_SHARE ?= $(SHARE)
LINUX_419_9P_ARGS ?= --9p $(LINUX_419_SHARE) --9p-tag share
LINUX_419_MAX_STEPS ?= 0

linux-4.19-build:
	./misc/linux-4.19/build.sh

linux-4.19-share: linux-3.19-share

linux-4.19-boot: linux-4.19-share
	cargo run --release --quiet --manifest-path rust/rbrix/Cargo.toml -- \
	    --boot --image $(LINUX_419_IMAGE) --dtb $(LINUX_419_DTB) \
	    --initramfs $(LINUX_419_INITRAMFS) \
	    --initramfs-base $(LINUX_419_INITRAMFS_BASE) \
	    --max-steps $(LINUX_419_MAX_STEPS) $(LINUX_419_9P_ARGS) $(RUST_BOOT_ARGS)

linux-4.19-check: linux-4.19-share
	$(PYTHON) scripts/rust_boot_check.py --timeout $${RUST_BOOT_TIMEOUT:-300} \
	    --image $(LINUX_419_IMAGE) --dtb $(LINUX_419_DTB) \
	    --initramfs $(LINUX_419_INITRAMFS) \
	    --initramfs-base $(LINUX_419_INITRAMFS_BASE) $(LINUX_419_9P_ARGS)

# Linux 5.15.227: same VExpress board/boot protocol, 128 MiB guest. The
# initramfs is the shared 3.19 BusyBox rootfs at 16 MiB (32 MiB if needed).
LINUX_515_DIR ?= build/linux-5.15
LINUX_515_IMAGE ?= $(LINUX_515_DIR)/Image-5.15.227
LINUX_515_DTB ?= $(LINUX_515_DIR)/vexpress-brix-5.15.dtb
LINUX_515_INITRAMFS ?= $(LINUX_515_DIR)/initramfs-5.15.227.cpio.gz
LINUX_515_INITRAMFS_BASE ?= 0x01000000
LINUX_515_SHARE ?= $(SHARE)
LINUX_515_9P_ARGS ?= --9p $(LINUX_515_SHARE) --9p-tag share
LINUX_515_MAX_STEPS ?= 0

linux-5.15-build:
	./misc/linux-5.15/build.sh

linux-5.15-share: linux-3.19-share

linux-5.15-boot: linux-5.15-share
	cargo run --release --quiet --manifest-path rust/rbrix/Cargo.toml -- \
	    --boot --image $(LINUX_515_IMAGE) --dtb $(LINUX_515_DTB) \
	    --initramfs $(LINUX_515_INITRAMFS) \
	    --initramfs-base $(LINUX_515_INITRAMFS_BASE) \
	    --max-steps $(LINUX_515_MAX_STEPS) $(LINUX_515_9P_ARGS) $(RUST_BOOT_ARGS)

linux-5.15-check: linux-5.15-share
	$(PYTHON) scripts/rust_boot_check.py --timeout $${RUST_BOOT_TIMEOUT:-300} \
	    --image $(LINUX_515_IMAGE) --dtb $(LINUX_515_DTB) \
	    --initramfs $(LINUX_515_INITRAMFS) \
	    --initramfs-base $(LINUX_515_INITRAMFS_BASE) $(LINUX_515_9P_ARGS)

# Linux 6.19.14: latest 6.x, same VExpress board and 128 MiB guest. VExpress
# support lives in mach-versatile/Kconfig in 6.x.
LINUX_619_DIR ?= build/linux-6.19
LINUX_619_IMAGE ?= $(LINUX_619_DIR)/Image-6.19.14
LINUX_619_DTB ?= $(LINUX_619_DIR)/vexpress-brix-6.19.dtb
LINUX_619_INITRAMFS ?= $(LINUX_619_DIR)/initramfs-6.19.14.cpio.gz
LINUX_619_INITRAMFS_BASE ?= 0x01000000
LINUX_619_SHARE ?= $(SHARE)
LINUX_619_9P_ARGS ?= --9p $(LINUX_619_SHARE) --9p-tag share
LINUX_619_MAX_STEPS ?= 0

linux-6.19-build:
	./misc/linux-6.19/build.sh

linux-6.19-share: linux-3.19-share

linux-6.19-boot: linux-6.19-share
	cargo run --release --quiet --manifest-path rust/rbrix/Cargo.toml -- \
	    --boot --image $(LINUX_619_IMAGE) --dtb $(LINUX_619_DTB) \
	    --initramfs $(LINUX_619_INITRAMFS) \
	    --initramfs-base $(LINUX_619_INITRAMFS_BASE) \
	    --max-steps $(LINUX_619_MAX_STEPS) $(LINUX_619_9P_ARGS) $(RUST_BOOT_ARGS)

linux-6.19-check: linux-6.19-share
	$(PYTHON) scripts/rust_boot_check.py --timeout $${RUST_BOOT_TIMEOUT:-300} \
	    --image $(LINUX_619_IMAGE) --dtb $(LINUX_619_DTB) \
	    --initramfs $(LINUX_619_INITRAMFS) \
	    --initramfs-base $(LINUX_619_INITRAMFS_BASE) \
	    --max-steps $(LINUX_619_MAX_STEPS) $(LINUX_619_9P_ARGS)

# Linux 2.6.39.4: pre-device-tree, board files + ATAGS, 128 MiB. No 9P.
LINUX_26_DIR ?= build/linux-2.6.39
LINUX_26_IMAGE ?= $(LINUX_26_DIR)/Image-2.6.39.4
LINUX_26_INITRAMFS ?= $(LINUX_26_DIR)/initramfs-2.6.39.4.cpio.gz
LINUX_26_INITRAMFS_BASE ?= 0x01000000
LINUX_26_CMDLINE ?= console=ttyAMA0 mem=128M rdinit=/init
LINUX_26_9P_ARGS ?= --9p $(SHARE) --9p-tag share

linux-2.6-build:
	./misc/linux-2.6.39/build.sh

linux-2.6-boot:
	cargo run --release --quiet --manifest-path rust/rbrix/Cargo.toml -- \
	    --boot --atags --image $(LINUX_26_IMAGE) \
	    --initramfs $(LINUX_26_INITRAMFS) \
	    --initramfs-base $(LINUX_26_INITRAMFS_BASE) \
	    --cmdline "$(LINUX_26_CMDLINE)" --max-steps 0 $(LINUX_26_9P_ARGS) $(RUST_BOOT_ARGS)

linux-2.6-check:
	./misc/linux-2.6.39/check.sh

# Browser demo: the same 3.19 image booted by the wasm32 machine, with the
# Lodolite terminal linked straight into the module's PL011. Artifacts are
# staged in web/linux/ so the local server and the Pages deploy are identical.
LINUX_WASM_WEB ?= web/linux
# Optional host share packed into web/linux/share.bin for the browser.  Set
# LINUX_WASM_SHARE=empty to skip and keep the built-in DemoFs.
LINUX_WASM_SHARE ?= $(SHARE)
LINUX_WASM_ARTIFACT := rust/arm-linux-wasm/target/wasm32-unknown-unknown/release/arm_linux_wasm.wasm

linux-wasm:
	cargo build --manifest-path rust/arm-linux-wasm/Cargo.toml \
	    --release --target wasm32-unknown-unknown
	@mkdir -p $(LINUX_WASM_WEB)
	cp $(LINUX_WASM_ARTIFACT) $(LINUX_WASM_WEB)/linux-machine.wasm
	gzip -9 -n -c $(LINUX_319_IMAGE) > $(LINUX_WASM_WEB)/Image-3.19.8.gz
	cp $(LINUX_319_DTB) $(LINUX_319_INITRAMFS) $(LINUX_WASM_WEB)/
	@if [ -f "$(LINUX_419_IMAGE)" ]; then \
	    gzip -9 -n -c $(LINUX_419_IMAGE) > $(LINUX_WASM_WEB)/Image-4.19.325.gz; \
	    cp $(LINUX_419_DTB) $(LINUX_WASM_WEB)/vexpress-brix-4.19.dtb; \
	    cp $(LINUX_419_INITRAMFS) $(LINUX_WASM_WEB)/initramfs-4.19.325.cpio.gz; \
	fi
	@if [ -f "$(LINUX_515_IMAGE)" ]; then \
	    gzip -9 -n -c $(LINUX_515_IMAGE) > $(LINUX_WASM_WEB)/Image-5.15.227.gz; \
	    cp $(LINUX_515_DTB) $(LINUX_WASM_WEB)/vexpress-brix-5.15.dtb; \
	    cp $(LINUX_515_INITRAMFS) $(LINUX_WASM_WEB)/initramfs-5.15.227.cpio.gz; \
	fi
	@if [ -f "$(LINUX_619_IMAGE)" ]; then \
	    gzip -9 -n -c $(LINUX_619_IMAGE) > $(LINUX_WASM_WEB)/Image-6.19.14.gz; \
	    cp $(LINUX_619_DTB) $(LINUX_WASM_WEB)/vexpress-brix-6.19.dtb; \
	    cp $(LINUX_619_INITRAMFS) $(LINUX_WASM_WEB)/initramfs-6.19.14.cpio.gz; \
	fi
	@if [ -f "$(LINUX_26_IMAGE)" ]; then \
	    gzip -9 -n -c $(LINUX_26_IMAGE) > $(LINUX_WASM_WEB)/Image-2.6.39.4.gz; \
	    cp $(LINUX_26_INITRAMFS) $(LINUX_WASM_WEB)/initramfs-2.6.39.4.cpio.gz; \
	fi
	@if [ -d "$(LINUX_WASM_SHARE)" ]; then \
	    python3 scripts/pack-share.py --dir "$(LINUX_WASM_SHARE)" \
	        --out "$(LINUX_WASM_WEB)/share.bin"; \
	else \
	    rm -f "$(LINUX_WASM_WEB)/share.bin"; \
	fi

linux-wasm-check: linux-wasm
	$(NODE) scripts/linux-wasm-check.mjs --dir $(LINUX_WASM_WEB)

linux-4.19-wasm-check: linux-wasm
	$(NODE) scripts/linux-wasm-check.mjs --dir $(LINUX_WASM_WEB) --kernel 4.19

linux-5.15-wasm-check: linux-wasm
	$(NODE) scripts/linux-wasm-check.mjs --dir $(LINUX_WASM_WEB) --kernel 5.15

linux-6.19-wasm-check: linux-wasm
	$(NODE) scripts/linux-wasm-check.mjs --dir $(LINUX_WASM_WEB) --kernel 6.19

linux-2.6-wasm-check: linux-wasm
	$(NODE) scripts/linux-wasm-check.mjs --dir $(LINUX_WASM_WEB) --kernel 2.6

linux-wasm-serve: linux-wasm
	python3 -m http.server $${LINUX_WASM_PORT:-8080} --directory web

# P1 gate: boot with a temporary host share, then read and write /mnt/share.


# P1 full gate: the same guest suite the JS boot runs, on the Rust appliance.


# Decode census: boot the real kernel/initramfs/dtb and histogram every
# decoded A32 mnemonic until the guest shell prompt. Docker-free; writes








# Measured envelope: every stop in STOPS is run twice and compared byte-for-byte.
# CI runs this target in the boot job.


# Negative control: inject a host-clock leak on the guest-visible time path and












umpire:
	BRIX_PAYLOAD_IMAGE=$(PAYLOAD_IMAGE) sh misc/build-umpire-guest.sh





# Bare-metal UMPIRE: run the freestanding menu client on the Rust core with the
# flat-RAM ELF loader and syscall shim. Interactive stdin/stdout; pipe keys in
# for a scripted transcript.
UMPIRE_PLAY ?= ./share/umpire-play
umpire-core:
	@if [ ! -f "$(UMPIRE_PLAY)" ]; then \
		echo "umpire-core: $(UMPIRE_PLAY) is missing"; \
		echo "  build it first with: make umpire"; \
		exit 1; \
	fi
	cargo run --quiet --manifest-path rust/rbrix/Cargo.toml -- \
	    --baremetal $(UMPIRE_PLAY)

# Differential: bare-metal transcript vs qemu-arm over scripted key sequences.
# Needs Docker and the pinned payload image.
umpire-core-check:
	$(PYTHON) scripts/umpire_core_diff.py --image $(PAYLOAD_IMAGE)



# Two-player referee: no_std game core + one authority, two line clients.
game-core-test:
	cargo test --manifest-path rust/game-core/Cargo.toml

referee-test:
	cargo test --manifest-path rust/referee-cli/Cargo.toml

referee-selftest:
	cargo run --quiet --manifest-path rust/referee-cli/Cargo.toml -- --game umpire --selftest
	cargo run --quiet --manifest-path rust/referee-cli/Cargo.toml -- --game checkers --selftest

referee-check: game-core-test referee-test referee-selftest

# ARM appliance: one text menu, no framebuffer, games compiled into the guest.
referee-demo:
	cargo build --quiet --manifest-path rust/referee-cli/Cargo.toml
	$(PYTHON) scripts/referee-demo.py --game $(GAME)

game-app:
	sh misc/build-game-app.sh

game-app-check: web
	node scripts/game-app-check.mjs \
	    --wasm web/arm-machine.wasm --elf web/game-appliance.elf

# World Maker reference gate. Requires the owner's Lokarta checkout because
# the generated tables and the rules oracle both read its data packs. CI has
# no ../lokarta; the workflow runs this only when the checkout is present and
# says so explicitly. Locally, a missing checkout is an error, not a skip.
world-maker-check:
	@if [ ! -f "$(WORLD_MAKER_REF)/data/scenes.json" ]; then \
	    echo "world-maker-check: reference checkout not found at $(WORLD_MAKER_REF)"; \
	    echo "  set WORLD_MAKER_REF=/path/to/lokarta"; \
	    exit 1; \
	fi
	@tmp=$$(mktemp "$${TMPDIR:-/tmp}/world-maker-data.XXXXXX"); \
	    trap 'rm -f "$$tmp"' EXIT; \
	    $(PYTHON) scripts/generate-world-maker.py "$(WORLD_MAKER_REF)" > "$$tmp"; \
	    if ! diff -u rust/game-core/src/world_maker_data.rs "$$tmp"; then \
	        echo "world-maker-check: generated data is stale; regenerate with:"; \
	        echo "  python3 scripts/generate-world-maker.py $(WORLD_MAKER_REF) > rust/game-core/src/world_maker_data.rs"; \
	        exit 1; \
	    fi
	$(PYTHON) scripts/world-maker-oracle.py "$(WORLD_MAKER_REF)"

# GPU appliance (B28): syscall 400 + published ldlt-gles device.
# The protocol and device now live in standalone crates. Point these at the
# sibling checkouts (override GPU_PROTOCOL_DIR / GPU_DEVICE_DIR if needed).
GPU_PROTOCOL_DIR ?= ../ldlt-gpu-protocol
GPU_DEVICE_DIR ?= ../ldlt-gpu-device

gpu-protocol-test:
	@test -f "$(GPU_PROTOCOL_DIR)/Cargo.toml" || { \
	    echo "gpu-protocol-test: missing $(GPU_PROTOCOL_DIR); set GPU_PROTOCOL_DIR to the ldlt-gpu-protocol checkout" >&2; \
	    exit 1; \
	}
	cargo test --manifest-path "$(GPU_PROTOCOL_DIR)/Cargo.toml"

gpu-device-test:
	@test -f "$(GPU_DEVICE_DIR)/Cargo.toml" || { \
	    echo "gpu-device-test: missing $(GPU_DEVICE_DIR); set GPU_DEVICE_DIR to the ldlt-gpu-device checkout" >&2; \
	    exit 1; \
	}
	cargo test --manifest-path "$(GPU_DEVICE_DIR)/Cargo.toml"

gpu-selftest:
	cargo run --quiet --manifest-path rust/rbrix/Cargo.toml -- --gpu-selftest

gpu-selftest-negative:
	@if cargo run --quiet --manifest-path rust/rbrix/Cargo.toml -- --gpu-selftest-negative; then \
	    echo "gpu-selftest-negative: FAIL (corrupt stream was accepted)" >&2; \
	    exit 1; \
	else \
	    echo "gpu-selftest-negative: PASS (corrupt stream rejected)"; \
	fi

gpu-app: game-app
	cargo run --quiet --manifest-path rust/rbrix/Cargo.toml -- \
	    --baremetal share/game-appliance

gpu-check: game-app
	@if [ "$${GPU_EXPECT_NEGATIVE:-0}" = "1" ]; then \
	    $(PYTHON) scripts/gpu-check.py --negative; \
	else \
	    $(PYTHON) scripts/gpu-check.py --elf share/game-appliance --hash $(GPU_HASH); \
	fi

gpu-check-negative:
	$(PYTHON) scripts/gpu-check.py --negative

# Browser GPU path (B28d): syscall 400 serviced by the wasm machine.
gpu-frame-check: web
	node scripts/arm-gpu-frame-check.mjs \
	    --wasm web/arm-machine.wasm --elf web/game-appliance.elf

# Headless Chrome smoke check for the 3D workload selector. Local only (Chrome).
SPIN_PAGE_SHOT ?= $(or $(TMPDIR),/tmp)/brix-spin-page.png
spin-page-check: web
	node scripts/spin-page-check.mjs --out $(SPIN_PAGE_SHOT)

# Browser machine: arm-core + ELF loader + syscall shim compiled to wasm32.
# The site is served from web/ (GitHub Pages, main:/web).
web:
	cargo build --manifest-path rust/arm-wasm/Cargo.toml \
	    --release --target wasm32-unknown-unknown
	cp rust/arm-wasm/target/wasm32-unknown-unknown/release/arm_wasm.wasm \
	    web/arm-machine.wasm
	@if [ -f share/game-appliance ]; then \
		cp share/game-appliance web/game-appliance.elf; \
	elif [ -f web/game-appliance.elf ]; then \
		echo "web: using committed web/game-appliance.elf"; \
	else \
		echo "web: no game appliance ELF (run: make game-app)"; \
		exit 1; \
	fi
	@if [ -f share/umpire-play ]; then \
		cp share/umpire-play web/umpire-play.elf; \
	elif [ -f web/umpire-play.elf ]; then \
		echo "web: using committed web/umpire-play.elf"; \
	else \
		echo "web: no UMPIRE ELF (run: make umpire)"; \
		exit 1; \
	fi

web-check: web
	node web/actions.check.mjs
	node scripts/arm-wasm-check.mjs \
	    --wasm web/arm-machine.wasm --elf web/umpire-play.elf
	node scripts/game-app-check.mjs \
	    --wasm web/arm-machine.wasm --elf web/game-appliance.elf
	node scripts/arm-gpu-frame-check.mjs \
	    --wasm web/arm-machine.wasm --elf web/game-appliance.elf
