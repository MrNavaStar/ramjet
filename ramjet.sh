#!/bin/bash
set -euo pipefail

export REPO_ROOT="$(git rev-parse --show-toplevel)"
export BUILD_DIR="$REPO_ROOT/.build"
export CONFIG_DIR="$REPO_ROOT/config"
export KERNEL_DIR="$REPO_ROOT/os/kernel"

action="$1"

case "$action" in
    config-kernel)
        $REPO_ROOT/scripts/kernel.sh config
        ;;
    build)
        $REPO_ROOT/scripts/kernel.sh build
        ;;
    *)
        echo "Unknown action: $action. Use 'config-kernel' or 'build'."
        exit 1
        ;;
esac
