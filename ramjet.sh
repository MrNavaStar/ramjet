#!/bin/bash
set -euo pipefail

export REPO_ROOT="$(git rev-parse --show-toplevel)"
export BUILD_DIR="$REPO_ROOT/.build"
export CONFIG_DIR="$REPO_ROOT/config"

build () {
    $REPO_ROOT/scripts/kernel.sh build
    $REPO_ROOT/scripts/init.sh build

    cd "$BUILD_DIR/rootfs"
    mkdir -p "$BUILD_DIR/initramfs"
    find . -print0 | cpio --null -o -H newc > "$BUILD_DIR/initramfs/initramfs.cpio"
    zstd -T0 --ultra -22 -f "$BUILD_DIR/initramfs/initramfs.cpio"

}

action="$1"
case "$action" in
    config-kernel)
        $REPO_ROOT/scripts/kernel.sh config
        ;;
    build)
        build
        ;;
    run)
        build
        qemu-system-x86_64 -kernel "$BUILD_DIR/kernel/arch/x86/boot/bzImage" -initrd "$BUILD_DIR/initramfs/initramfs.cpio.zst"
        ;;
    *)
        echo "Unknown action: $action. Use 'config-kernel' or 'build'."
        exit 1
        ;;
esac
