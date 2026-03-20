#!/bin/bash
CONFIG_NAME="tiny"

CONFIG_FILE="$CONFIG_DIR/kernel/$CONFIG_NAME.config" 
DEFCONFIG_FILE="$CONFIG_DIR/kernel/$CONFIG_NAME.defconfig"

mkdir -p "$BUILD_DIR/kernel" "$CONFIG_DIR/kernel"
cd "$REPO_ROOT/os/kernel"

config () {
    # --- load existing config if present ---
    if [[ -f "$CONFIG_FILE" ]]; then
        echo "[*] Loading existing config..."
        make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_FILE" olddefconfig
    else
        echo "[*] No existing config, generating tinyconfig..."
        make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_FILE" tinyconfig
    fi

    # --- open config UI ---
    echo "[*] Opening menuconfig..."
    make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_FILE" menuconfig

    # --- save minimal config ---
    echo "[*] Saving minimal defconfig..."
    make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_FILE" savedefconfig

    cp "$BUILD_DIR/kernel/defconfig" "$DEFCONFIG_FILE"

    echo "[✓] Saved:"
    echo "    Full config:    $CONFIG_FILE"
    echo "    Minimal config: $DEFCONFIG_FILE"
}

build() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        echo "[!] No config found."
        exit 1
    fi

    echo "[*] Applying config..."
    make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_FILE" olddefconfig

    echo "[*] Building kernel..."
    make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_FILE" -j"$(nproc)" all
    strip --strip-debug "$BUILD_DIR/kernel/arch/x86/boot/bzImage"

    echo "[✓] Build complete."
}

# --- Main ---
case "${1:-}" in
    config) config ;;
    build)  build ;;
    *)
        echo "Usage: $0 {config|build}"
        exit 1
        ;;
esac
