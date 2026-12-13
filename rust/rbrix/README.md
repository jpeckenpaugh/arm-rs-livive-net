# rbrix

**Lodolite Brix** is an ARMv7-A Versatile Express state machine with a native
Linux runner and a wasm32 browser console. **Rust Brix** (`rbrix`) is the Rust
implementation.

```sh
cargo install rbrix
```

The runner expects Linux boot blobs supplied by the caller:

```sh
rbrix --boot \
  --image build/linux-3.19/Image-3.19.8 \
  --dtb build/linux-3.19/vexpress-brix-3.19.dtb \
  --initramfs build/linux-3.19/initramfs-3.19.8.cpio.gz \
  --initramfs-base 0x00800000 \
  --9p ./share --9p-tag share
```

2.6 uses `--atags --cmdline "console=ttyAMA0 mem=128M rdinit=/init"` and no
DTB. The guest mounts the host share at `/mnt/share` with 9P tag `share`.

Bare-metal ELF execution and the GPU self-test are also available. Kernel and
userspace assets are built by the parent project; they are not embedded in
this crate.
