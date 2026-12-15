#!/usr/bin/env bash

MAIN_SCRIPT_DIR=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
USED_FROM_DIR=$PWD
NODE_PM=pnpm
export MAIN_SCRIPT_DIR USED_FROM_DIR NODE_PM

source "$MAIN_SCRIPT_DIR/scripts/setup-menu.sh"
setup_menu "$MAIN_SCRIPT_DIR" entrypoint.sh "Настройка окружения" "Выход"
