#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git rev-parse --show-toplevel)"

# --- config ---
KERNEL_DIR="$REPO_ROOT/os/kernel"
BUILD_DIR="$REPO_ROOT/.build/kernel"
CONFIG_DIR="$REPO_ROOT/config/kernel"
CONFIG_NAME="tiny"
# allow overriding config UI (menuconfig/nconfig/xconfig/oldconfig)
CONFIG_TARGET="${1:-menuconfig}"

mkdir -p "$BUILD_DIR" "$CONFIG_DIR"
cd "$KERNEL_DIR"

# --- load existing config if present ---
if [[ -f "$CONFIG_DIR/$CONFIG_NAME.config" ]]; then
    echo "[*] Loading existing config..."
    make O="$BUILD_DIR" KCONFIG_CONFIG="$CONFIG_DIR/$CONFIG_NAME.config" olddefconfig
else
    echo "[*] No existing config, generating tinyconfig..."
    make O="$BUILD_DIR" KCONFIG_CONFIG="$CONFIG_DIR/$CONFIG_NAME.config" tinyconfig
fi

# --- open config UI ---
echo "[*] Opening $CONFIG_TARGET..."
make O="$BUILD_DIR" KCONFIG_CONFIG="$CONFIG_DIR/$CONFIG_NAME.config" "$CONFIG_TARGET"

# --- save minimal config ---
echo "[*] Saving minimal defconfig..."
make O="$BUILD_DIR" KCONFIG_CONFIG="$CONFIG_DIR/$CONFIG_NAME.config" savedefconfig

cp "$BUILD_DIR/defconfig" "$CONFIG_DIR/$CONFIG_NAME.defconfig"

echo "[✓] Saved:"
echo "    Full config:    $CONFIG_DIR/$CONFIG_NAME.config"
echo "    Minimal config: $CONFIG_DIR/$CONFIG_NAME.defconfig"
