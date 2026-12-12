#!/bin/sh
# Build Linux 2.6.39.4 for the arm-rs Rust ARM machine.
#
#   ./misc/linux-2.6.39/build.sh
#
# 2.6.39 is the last 2.6 kernel and predates device tree.  VExpress is a
# board file + ATAGS machine, so there is no DTB: the image is booted with
# `arm-run --boot --atags`.  The build reuses the pinned Debian stretch/GCC
# 6.3 toolchain image from 3.19 and repacks the stock 3.10 OABI/FPA
# initramfs (the 2.6-era userspace) as gzip, because 2.6 has no LZO initrd.
#
# Outputs land in build/linux-2.6.39/.
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/../.." && pwd)
TAG=armjs-linux-3.19

if ! docker image inspect "$TAG" >/dev/null 2>&1; then
    echo "==> building toolchain image $TAG"
    docker build --platform linux/amd64 -t "$TAG" "$ROOT/misc/linux-3.19"
fi

mkdir -p "$ROOT/build/linux-2.6.39" "$ROOT/build/linux-2.6.39/work"
docker run --rm --platform linux/amd64 \
    --tmpfs /tmp \
    -v "$ROOT:/repo:ro" \
    -v "$ROOT/build/linux-2.6.39/work:/work" \
    -v "$ROOT/build/linux-2.6.39:/out" \
    "$TAG" \
    bash /repo/misc/linux-2.6.39/build-in-container.sh
