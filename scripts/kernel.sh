#!/bin/bash
CONFIG_NAME="tiny"

CONFIG_FILE="$CONFIG_DIR/kernel/$CONFIG_NAME.config" 
DEFCONFIG_FILE="$CONFIG_DIR/kernel/$CONFIG_NAME.defconfig"

mkdir -p "$BUILD_DIR/kernel" "$CONFIG_DIR/kernel"
cd "$KERNEL_DIR"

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

build () {
    if [[ -f "$CONFIG_FILE" ]]; then 
        echo "[*] Using full config: $CONFIG_PATH" 
        make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_FILE" olddefconfig 
    else 
        echo "[!] No config found, generate tinyconfig first" 
        exit 1 
    fi

    echo "[*] Building kernel..." 
    make O="$BUILD_DIR/kernel" -j "$(nproc)" KCONFIG_CONFIG="$CONFIG_FILE" all
}

action="$1"
case "$action" in
    config)
        config
        ;;
    build)
        build
        ;;
    *)
        exit 1
        ;;
esac
