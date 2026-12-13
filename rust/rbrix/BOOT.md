# `rbrix --boot`

Boots a Linux kernel on the Rust A32 CPU/device stack. Blobs are supplied
explicitly:

```sh
cargo run --release --manifest-path rust/rbrix/Cargo.toml -- \
  --boot --image build/linux-3.19/Image-3.19.8 \
  --dtb build/linux-3.19/vexpress-brix-3.19.dtb \
  --initramfs build/linux-3.19/initramfs-3.19.8.cpio.gz \
  --initramfs-base 0x00800000 --9p ./share --9p-tag share
```

2.6 uses `--atags --cmdline "console=ttyAMA0 mem=128M rdinit=/init"` and no
DTB. The guest share is mounted at `/mnt/share` with 9P tag `share`.

The loader places the image at `0x8000`, DTB at `0x100` (or ATAGS at `0x100`),
and the initramfs at the selected base. Use `--stop-at-shell` for scripted
gates and `--max-steps 0` for unlimited interactive runs.
