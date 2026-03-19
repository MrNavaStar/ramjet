#!/bin/bash
CONFIG_NAME="tiny"

mkdir -p "$BUILD_DIR/kernel" "$CONFIG_DIR/kernel"
cd "$KERNEL_DIR"

config () {
    # --- load existing config if present ---
    if [[ -f "$CONFIG_DIR/kernel/$CONFIG_NAME.config" ]]; then
        echo "[*] Loading existing config..."
        make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_DIR/kernel/$CONFIG_NAME.config" olddefconfig
    else
        echo "[*] No existing config, generating tinyconfig..."
        make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_DIR/kernel/$CONFIG_NAME.config" tinyconfig
    fi

    # --- open config UI ---
    echo "[*] Opening menuconfig..."
    make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_DIR/kernel/$CONFIG_NAME.config" menuconfig

    # --- save minimal config ---
    echo "[*] Saving minimal defconfig..."
    make O="$BUILD_DIR/kernel" KCONFIG_CONFIG="$CONFIG_DIR/kernel/$CONFIG_NAME.config" savedefconfig

    cp "$BUILD_DIR/kernel/defconfig" "$CONFIG_DIR/kernel/$CONFIG_NAME.defconfig"

    echo "[✓] Saved:"
    echo "    Full config:    $CONFIG_DIR/kernel/$CONFIG_NAME.config"
    echo "    Minimal config: $CONFIG_DIR/kernel/$CONFIG_NAME.defconfig"
}

action="$1"
case "$action" in
    config)
        config
        ;;
    build)
        echo "Building target"
        ;;
    *)
        echo "Unknown action: $action. Use 'config-kernel' or 'build'."
        exit 1
        ;;
esac
