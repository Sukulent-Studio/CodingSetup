#!/usr/bin/env bash

case "${1:-}" in
    -d|--description) printf '%s\n' "OpenCode"; exit ;;
esac

section_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd) || exit 1
source "$section_dir/../../scripts/setup-menu.sh"
setup_menu "$section_dir/agents" settings.sh "OpenCode" "Назад"
