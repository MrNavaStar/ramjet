#!/bin/bash

build () {
    cd "$REPO_ROOT/os/init" 
    cargo build --release --target x86_64-unknown-linux-musl --target-dir "$BUILD_DIR/init"

    mkdir -p "$BUILD_DIR/rootfs/bin"
    cp "$BUILD_DIR/init/x86_64-unknown-linux-musl/release/init" "$BUILD_DIR/rootfs/bin/init"
}

# --- Main ---
case "${1:-}" in
    build)  build ;;
    *)
        echo "Usage: $0 build"
        exit 1
        ;;
esac
